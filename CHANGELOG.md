# Changelog

## 3.0.1.2 - 2027-01-01

- Restore File Types registry features with per-user/per-computer snapshots; keep context-menu and SendTo registrations volatile and clean up persistent changes on exit.
- Widen the association editor's Save button for longer translations, and skip SendTo save prompts when no changes were made.
- Show an ellipsis on the Associations shortcut when its localized label is too long, and display the full translated label as a tooltip.
- Round the input-field corners on Windows 11 to better match its native visual style.
- Expand the Main, Settings, Associations, and File Types windows and enlarge/wrap buttons for longer translations.
- Resize list-view headers to fit the active language, and translate profile-aware window titles.
- Expand the SendTo window, list view, and action buttons to give localized labels and target paths more room.
- Hide the main window and tray icon immediately while remove-on-exit cleanup completes, instead of leaving a frozen window visible.
- Initialize the PortableApps locale lookup before context-menu launchers run, preventing an undeclared-variable error when opening associated items.
- Update the executable file and product versions and the update-check version to `3.0.1.2`.
- Update `Readme.md` with the 3.0.1.2 release version.

## 3.0.1.0 - 2026-12-11

### Improvements

- The main window title now follows the active language pack.
- Configuration shortcut buttons wrap translated captions instead of truncating them.
- Second-instance requests use the registered app message rather than relying on a fixed window title, so localization does not prevent forwarding.

### Release metadata and documentation

- Updated the executable file and product versions and the update-check version to `3.0.1.0`.
- Updated `Readme.md` with the release highlights and current feature information.
