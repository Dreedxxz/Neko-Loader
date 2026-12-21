# UI smoke test — last run

- Result: **FAIL** (build exit 0, test exit 65)
- Commit: 1f7fc1b338cd5b67f08bfd2455c2eb8f46228e18
- Version: v1.7.2
- Simulator: iPad Air 13-inch (M4) (com.apple.CoreSimulator.SimRuntime.iOS-27-2)
- Steps: pick=success build=success test=success
- Run: https://github.com/Dreedxxz/Neko-Loader/actions/runs/50789693611
- Screenshots/logs: ui-test-results artifact on that run
- Screen recording: tests/last-run/recording.mp4 (15031536 bytes, also in the ui-test-results artifact)

## Failure lines
```
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:28: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : Failed to get background assertion for target app with pid 0: No failure details provided
test.log:<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
build.log:18 | + (instancetype)extensionWithIdentifier:(NSString *)identifier error:(NSError **)error;
build.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/LiveContainer/Tweaks/NSFileManager+GuestHooks.m:37:115: warning: undeclared selector 'hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:' [-Wundeclared-selector]
build.log:   37 |     swizzle(NSFileManager.class, @selector(createDirectoryAtPath:withIntermediateDirectories:attributes:error:), @selector(hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:));
```

## Log tail
```
Command line invocation:
    /Applications/Xcode_27.2.app/Contents/Developer/usr/bin/xcodebuild test-without-building -xctestrun DerivedData/Build/Products/NekoUITests_iphonesimulator27.2-arm64.xctestrun -destination "platform=iOS Simulator,id=D4F1CCB4-E658-404D-8AF3-1821603E8401" -resultBundlePath TestResults.xcresult CODE_SIGNING_ALLOWED=NO

Build settings from command line:
    CODE_SIGNING_ALLOWED = NO

Writing result bundle at path:
	/Users/runner/work/Neko-Loader/Neko-Loader/TestResults.xcresult

2026-12-21 11:35:29.338039+0000 NekoLoaderUITests-Runner[13312:44004] [Default] Running tests...
2026-12-21 11:35:29.664584+0000 NekoLoaderUITests-Runner[13312:44004] [UIKit App Config] Update the Info.plist: Launch screens will soon be required.
    t =      nans Interface orientation changed to Portrait
Test Suite 'All tests' started at 2026-12-21 11:35:47.832.
Test Suite 'NekoLoaderUITests.xctest' started at 2026-12-21 11:35:47.833.
Test Suite 'NekoLoaderUITests' started at 2026-12-21 11:35:47.833.
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' started.
    t =     0.06s Start Test at 2026-12-21 11:35:47.890
    t =     0.17s Set Up
    t =     0.19s     Open com.kdt.livecontainer.AAAAA11111
    t =     0.19s         Launch com.kdt.livecontainer.AAAAA11111
2026-12-21 11:35:49.556 xcodebuild[12980:42744] [MT] IDELaunchParametersSnapshot: debugger version lookup failed for path '<nil>': noURL
2026-12-21 11:35:49.557 xcodebuild[12980:42744] [MT] IDELaunchParametersSnapshot: no debugger version
objc[13312]: Class UIAccessibilityLoaderWebShared is implemented in both /private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.PlFbH9/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS 27.2.simruntime/Contents/Resources/RuntimeRoot/System/Library/AccessibilityBundles/WebCore.axbundle/WebCore (0x102680310) and /private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.PlFbH9/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS 27.2.simruntime/Contents/Resources/RuntimeRoot/System/Library/AccessibilityBundles/WebKit.axbundle/WebKit (0x1026b4398). This may cause spurious casting failures and mysterious crashes. One of the duplicates must be removed or renamed.
/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:28: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : Failed to get background assertion for target app with pid 0: No failure details provided
    t =    14.53s Tear Down
<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' failed (27.502 seconds).
Test Suite 'NekoLoaderUITests' failed at 2026-12-21 11:36:15.393.
	 Executed 1 test, with 2 failures (0 unexpected) in 27.502 (27.560) seconds
Test Suite 'NekoLoaderUITests.xctest' failed at 2026-12-21 11:36:15.395.
	 Executed 1 test, with 2 failures (0 unexpected) in 27.502 (27.562) seconds
Test Suite 'All tests' failed at 2026-12-21 11:36:15.396.
	 Executed 1 test, with 2 failures (0 unexpected) in 27.502 (27.564) seconds
2026-12-21 11:36:58.871 xcodebuild[12980:42744] [MT] IDETestOperationsObserverDebug: 124.573 elapsed -- Testing started completed.
2026-12-21 11:36:58.872 xcodebuild[12980:42744] [MT] IDETestOperationsObserverDebug: 0.000 sec, +0.000 sec -- start
2026-12-21 11:36:58.872 xcodebuild[12980:42744] [MT] IDETestOperationsObserverDebug: 124.573 sec, +124.573 sec -- end

Test session results, code coverage, and logs:
	/Users/runner/work/Neko-Loader/Neko-Loader/TestResults.xcresult

Failing tests:
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()

** TEST EXECUTE FAILED **

Testing started
```
