# UI smoke test — last run

- Result: **FAIL** (build exit 0, test exit 65)
- Commit: fb12cad4b18e819649c33f71709d702a85ceac49
- Version: v1.7.2
- Simulator: iPad Air 13-inch (M4) (com.apple.CoreSimulator.SimRuntime.iOS-27-2)
- Steps: pick=success build=success test=success
- Run: https://github.com/Dreedxxz/Neko-Loader/actions/runs/50805416840
- Screenshots/logs: ui-test-results artifact on that run
- Screen recording: tests/last-run/recording.mp4 (36610432 bytes, also in the ui-test-results artifact)

## Failure lines
```
test.log:<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
test.log:Launch attempt 1 did not reach foreground (state 1); retrying
test.log:<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
test.log:Launch attempt 2 did not reach foreground (state 1); retrying
test.log:<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
test.log:Launch attempt 3 did not reach foreground (state 1); retrying
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:65: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : failed: caught error: "Error Domain=NekoLoaderUITests Code=1 "App never reached foreground after 3 launches (state 1)" UserInfo={NSLocalizedDescription=App never reached foreground after 3 launches (state 1)}"
build.log:18 | + (instancetype)extensionWithIdentifier:(NSString *)identifier error:(NSError **)error;
build.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/LiveContainer/Tweaks/NSFileManager+GuestHooks.m:37:115: warning: undeclared selector 'hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:' [-Wundeclared-selector]
build.log:   37 |     swizzle(NSFileManager.class, @selector(createDirectoryAtPath:withIntermediateDirectories:attributes:error:), @selector(hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:));
```

## Log tail
```
Test Suite 'NekoLoaderUITests.xctest' started at 2026-12-21 13:11:00.486.
Test Suite 'NekoLoaderUITests' started at 2026-12-21 13:11:00.486.
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' started.
    t =     0.01s Start Test at 2026-12-21 13:11:00.498
2026-12-21 13:11:03.070 xcodebuild[14829:48487] [MT] IDELaunchParametersSnapshot: debugger version lookup failed for path '<nil>': noURL
2026-12-21 13:11:03.070 xcodebuild[14829:48487] [MT] IDELaunchParametersSnapshot: no debugger version
    t =     0.10s Set Up
    t =     0.11s     Open com.kdt.livecontainer.AAAAA11111
    t =     0.11s         Launch com.kdt.livecontainer.AAAAA11111
objc[15717]: Class UIAccessibilityLoaderWebShared is implemented in both /private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.Qh57lF/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS 27.2.simruntime/Contents/Resources/RuntimeRoot/System/Library/AccessibilityBundles/WebCore.axbundle/WebCore (0x106ef8310) and /private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.Qh57lF/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS 27.2.simruntime/Contents/Resources/RuntimeRoot/System/Library/AccessibilityBundles/WebKit.axbundle/WebKit (0x106f2c398). This may cause spurious casting failures and mysterious crashes. One of the duplicates must be removed or renamed.
    t =     9.66s             Setting up automation session
<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
    t =    69.71s             Wait for com.kdt.livecontainer.AAAAA11111 to idle
    t =    70.72s     Wait for com.kdt.livecontainer.AAAAA11111 to become Running Foreground
Launch attempt 1 did not reach foreground (state 1); retrying
    t =    90.74s     Terminate com.kdt.livecontainer.AAAAA11111:0
    t =    93.77s     Open com.kdt.livecontainer.AAAAA11111
    t =    93.77s         Launch com.kdt.livecontainer.AAAAA11111
2026-12-21 13:12:34.396 xcodebuild[14829:48487] [MT] IDELaunchParametersSnapshot: debugger version lookup failed for path '<nil>': noURL
2026-12-21 13:12:34.396 xcodebuild[14829:48487] [MT] IDELaunchParametersSnapshot: no debugger version
    t =    94.81s             Setting up automation session
<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
    t =   154.85s             Wait for com.kdt.livecontainer.AAAAA11111 to idle
    t =   155.86s     Wait for com.kdt.livecontainer.AAAAA11111 to become Running Foreground
Launch attempt 2 did not reach foreground (state 1); retrying
    t =   175.88s     Terminate com.kdt.livecontainer.AAAAA11111:0
    t =   178.88s     Open com.kdt.livecontainer.AAAAA11111
    t =   178.88s         Launch com.kdt.livecontainer.AAAAA11111
2026-12-21 13:13:59.393 xcodebuild[14829:48487] [MT] IDELaunchParametersSnapshot: debugger version lookup failed for path '<nil>': noURL
2026-12-21 13:13:59.393 xcodebuild[14829:48487] [MT] IDELaunchParametersSnapshot: no debugger version
    t =   180.73s             Setting up automation session
<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
    t =   240.77s             Wait for com.kdt.livecontainer.AAAAA11111 to idle
    t =   241.77s     Wait for com.kdt.livecontainer.AAAAA11111 to become Running Foreground
Launch attempt 3 did not reach foreground (state 1); retrying
    t =   261.78s     Terminate com.kdt.livecontainer.AAAAA11111:0
/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:65: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : failed: caught error: "Error Domain=NekoLoaderUITests Code=1 "App never reached foreground after 3 launches (state 1)" UserInfo={NSLocalizedDescription=App never reached foreground after 3 launches (state 1)}"
<unknown>:0: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : Test skipped: threw error "App never reached foreground after 3 launches (state 1)"
    t =   273.73s Tear Down
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' failed (274.021 seconds).
Test Suite 'NekoLoaderUITests' failed at 2026-12-21 13:15:34.520.
	 Executed 1 test, with 1 test skipped and 4 failures (1 unexpected) in 274.021 (274.033) seconds
Test Suite 'NekoLoaderUITests.xctest' failed at 2026-12-21 13:15:34.530.
	 Executed 1 test, with 1 test skipped and 4 failures (1 unexpected) in 274.021 (274.044) seconds
Test Suite 'All tests' failed at 2026-12-21 13:15:34.530.
	 Executed 1 test, with 1 test skipped and 4 failures (1 unexpected) in 274.021 (274.051) seconds
2026-12-21 13:16:09.615 xcodebuild[14829:48487] [MT] IDETestOperationsObserverDebug: 340.945 elapsed -- Testing started completed.
2026-12-21 13:16:09.615 xcodebuild[14829:48487] [MT] IDETestOperationsObserverDebug: 0.000 sec, +0.000 sec -- start
2026-12-21 13:16:09.615 xcodebuild[14829:48487] [MT] IDETestOperationsObserverDebug: 340.945 sec, +340.945 sec -- end

Test session results, code coverage, and logs:
	/Users/runner/work/Neko-Loader/Neko-Loader/TestResults.xcresult

Failing tests:
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()

** TEST EXECUTE FAILED **

Testing started
```
