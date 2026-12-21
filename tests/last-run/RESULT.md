# UI smoke test — last run

- Result: **FAIL** (build exit 0, test exit 65)
- Commit: 08169d0ca237bd1e729ade19a992f02494c32c7f
- Version: v1.7.2
- Simulator: iPad Air 13-inch (M4) (com.apple.CoreSimulator.SimRuntime.iOS-27-2)
- Steps: pick=success build=success test=success
- Run: https://github.com/Dreedxxz/Neko-Loader/actions/runs/50801686715
- Screenshots/logs: ui-test-results artifact on that run
- Screen recording: tests/last-run/recording.mp4 (25757135 bytes, also in the ui-test-results artifact)

## Failure lines
```
test.log:<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
test.log:Launch attempt 1 did not reach foreground (state 1); retrying
test.log:<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
test.log:Launch attempt 2 did not reach foreground (state 1); retrying
test.log:<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
test.log:Launch attempt 3 did not reach foreground (state 1); retrying
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:62: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertEqual failed: ("XCUIApplicationState(rawValue: 1)") is not equal to ("XCUIApplicationState(rawValue: 4)") - App never reached foreground after 3 launches
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:131: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertTrue failed - install feedback card never appeared
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:133: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertTrue failed - seed install finished card missing
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:79: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertTrue failed - Missing element: My Apps heading
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:79: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertTrue failed - Missing element: seeded guest card
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:69: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : Element Target Application 'com.kdt.livecontainer.AAAAA11111' cannot request screenshot data because it does not exist
build.log:18 | + (instancetype)extensionWithIdentifier:(NSString *)identifier error:(NSError **)error;
build.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/LiveContainer/Tweaks/NSFileManager+GuestHooks.m:37:115: warning: undeclared selector 'hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:' [-Wundeclared-selector]
build.log:   37 |     swizzle(NSFileManager.class, @selector(createDirectoryAtPath:withIntermediateDirectories:attributes:error:), @selector(hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:));
```

## Log tail
```
    t =   336.77s     Checking `Expect predicate `existsNoRetry == 1` for object "Test Guest" StaticText`
    t =   336.77s         Checking existence of `"Test Guest" StaticText`
    t =   336.77s         Capturing element debug description
    t =   337.72s     Checking `Expect predicate `existsNoRetry == 1` for object "Test Guest" StaticText`
    t =   337.72s         Checking existence of `"Test Guest" StaticText`
    t =   337.72s         Capturing element debug description
    t =   338.77s     Checking `Expect predicate `existsNoRetry == 1` for object "Test Guest" StaticText`
    t =   338.77s         Checking existence of `"Test Guest" StaticText`
    t =   338.77s         Capturing element debug description
    t =   339.72s     Checking `Expect predicate `existsNoRetry == 1` for object "Test Guest" StaticText`
    t =   339.72s         Checking existence of `"Test Guest" StaticText`
    t =   339.72s         Capturing element debug description
    t =   340.79s     Checking `Expect predicate `existsNoRetry == 1` for object "Test Guest" StaticText`
    t =   340.79s         Checking existence of `"Test Guest" StaticText`
    t =   340.79s         Capturing element debug description
    t =   341.73s     Checking `Expect predicate `existsNoRetry == 1` for object "Test Guest" StaticText`
    t =   341.74s         Checking existence of `"Test Guest" StaticText`
    t =   341.74s         Capturing element debug description
    t =   342.80s     Checking `Expect predicate `existsNoRetry == 1` for object "Test Guest" StaticText`
    t =   342.80s         Checking existence of `"Test Guest" StaticText`
    t =   342.80s         Capturing element debug description
    t =   343.75s     Checking `Expect predicate `existsNoRetry == 1` for object "Test Guest" StaticText`
    t =   343.75s         Checking existence of `"Test Guest" StaticText`
    t =   343.75s         Capturing element debug description
    t =   344.72s     Checking `Expect predicate `existsNoRetry == 1` for object "Test Guest" StaticText`
    t =   344.72s         Checking existence of `"Test Guest" StaticText`
    t =   344.72s         Capturing element debug description
    t =   344.72s     Checking existence of `"Test Guest" StaticText`
    t =   345.72s     Checking existence of `"Test Guest" StaticText` (retry 1)
    t =   346.72s     Checking existence of `"Test Guest" StaticText` (retry 2)
    t =   346.72s Collecting debug information to assist test failure triage
/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:79: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertTrue failed - Missing element: seeded guest card
/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:69: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : Element Target Application 'com.kdt.livecontainer.AAAAA11111' cannot request screenshot data because it does not exist
    t =   346.74s Tear Down
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' failed (347.006 seconds).
Test Suite 'NekoLoaderUITests' failed at 2026-12-21 12:50:22.358.
	 Executed 1 test, with 9 failures (0 unexpected) in 347.006 (347.046) seconds
Test Suite 'NekoLoaderUITests.xctest' failed at 2026-12-21 12:50:22.361.
	 Executed 1 test, with 9 failures (0 unexpected) in 347.006 (347.049) seconds
Test Suite 'All tests' failed at 2026-12-21 12:50:22.361.
	 Executed 1 test, with 9 failures (0 unexpected) in 347.006 (347.061) seconds
2026-12-21 12:50:53.470 xcodebuild[9883:34786] [MT] IDETestOperationsObserverDebug: 415.870 elapsed -- Testing started completed.
2026-12-21 12:50:53.471 xcodebuild[9883:34786] [MT] IDETestOperationsObserverDebug: 0.000 sec, +0.000 sec -- start
2026-12-21 12:50:53.471 xcodebuild[9883:34786] [MT] IDETestOperationsObserverDebug: 415.870 sec, +415.870 sec -- end

Test session results, code coverage, and logs:
	/Users/runner/work/Neko-Loader/Neko-Loader/TestResults.xcresult

Failing tests:
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()

** TEST EXECUTE FAILED **

Testing started
```
