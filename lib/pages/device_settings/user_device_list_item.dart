import 'package:flutter/material.dart';
import 'package:matrix/matrix.dart';
import 'package:cynk/config/app_config.dart';
import 'package:cynk/l10n/l10n.dart';
import 'package:cynk/widgets/adaptive_dialogs/show_modal_action_popup.dart';
import '../../utils/date_time_extension.dart';
import '../../utils/matrix_sdk_extensions/device_extension.dart';
import '../../widgets/matrix.dart';

enum UserDeviceListItemAction { rename, remove }

class UserDeviceListItem extends StatelessWidget {
  final Device userDevice;
  final void Function(Device) remove;
  final void Function(Device) rename;

  const UserDeviceListItem(
    this.userDevice, {
    required this.remove,
    required this.rename,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isOwnDevice =
        userDevice.deviceId == Matrix.of(context).client.deviceID;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Material(
        borderRadius: BorderRadius.circular(AppConfig.borderRadius),
        clipBehavior: Clip.hardEdge,
        child: ListTile(
          onTap: () async {
            final action = await showModalActionPopup<UserDeviceListItemAction>(
              context: context,
              title: '${userDevice.displayName} (${userDevice.deviceId})',
              cancelLabel: L10n.of(context).cancel,
              actions: [
                AdaptiveModalAction(
                  value: UserDeviceListItemAction.rename,
                  icon: const Icon(Icons.edit_outlined),
                  label: L10n.of(context).changeDeviceName,
                ),
                if (!isOwnDevice)
                  AdaptiveModalAction(
                    value: UserDeviceListItemAction.remove,
                    icon: const Icon(Icons.delete_outlined),
                    label: L10n.of(context).delete,
                    isDestructive: true,
                  ),
              ],
            );
            if (action == null) return;
            switch (action) {
              case UserDeviceListItemAction.rename:
                rename(userDevice);
                break;
              case UserDeviceListItemAction.remove:
                remove(userDevice);
                break;
            }
          },
          leading: const CircleAvatar(
            foregroundColor: Colors.white,
            backgroundColor: Colors.grey,
            child: Icon(Icons.devices_outlined),
          ),
          title: Text(
            userDevice.displayname,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            L10n.of(context).lastActiveAgo(
              userDevice.lastSeenTs == null
                  ? 'Никогда'
                  : DateTime.fromMillisecondsSinceEpoch(
                      userDevice.lastSeenTs!,
                    ).localizedTimeShort(context),
            ),
            style: const TextStyle(fontWeight: FontWeight.w300),
          ),
        ),
      ),
    );
  }
}
