# IPA Practice Control Layout

User goal: keep actions balanced and easy to scan in IPA example cards and the
practice flow. This is presentation and localization work only.

| Surface/state | Primary action | Other actions | Exit |
| --- | --- | --- | --- |
| IPA detail example | Practice the returned example | Play its audio when available | Existing AppBar back |
| Recording ready/active | Start/stop recording | Existing cancel behavior | Existing leave confirmation |
| Recording stopped | Send the saved recording | Play or stop it, record again | Existing leave confirmation |
| Submitting | Existing progress state | Duplicate submission remains blocked | Existing blocked exit |
| Result | Done | Practice again | Existing back behavior |

The stopped-recording actions use one equal-width row with short localized
labels. The result actions and detail example actions each use two equal-width
buttons. Buttons retain a 48px minimum touch target, grow with large text, and
the example row measures the longest actual label before setting its height.
On narrow or large-text example cards, omit visual icons to leave room for the
labels. Keep all existing keys, callbacks, route behavior, playback and recording
state. Update focused test expectations for the shorter text.

Requested quick verification: format changed Dart files, regenerate localization
and check diff. Do not run tests, build or analyze in this pass. Rendered UI was
not reviewed.
