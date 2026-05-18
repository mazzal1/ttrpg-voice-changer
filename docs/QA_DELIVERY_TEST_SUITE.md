# QA delivery test suite

Run this suite before each release build:

1. **Launch and route audio**
   - App launches with no crash.
   - Input and output pickers show "System Default".
   - Selecting non-default input/output devices updates routing and no error banner appears.

2. **Live timbre switching**
   - Start speaking into selected microphone.
   - Switch between Deep Monstrous, Adult Male, Adult Female.
   - Confirm audible timbre change occurs in real time.

3. **Pause / resume**
   - Press Pause and verify processed output stops.
   - Press Resume and verify live processing resumes.

4. **Recording flow**
   - Start recording and speak for at least 5 seconds.
   - Stop recording and verify item appears in Saved Recordings list.
   - Open the saved file and verify processed audio was captured.

5. **Regression and failure handling**
   - Unplug/replug USB audio device while app is running.
   - Re-select devices and verify app remains responsive.
   - Verify invalid device selections produce a visible warning banner and app keeps running.
