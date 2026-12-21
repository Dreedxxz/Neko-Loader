# UI smoke test — last run

- Result: **FAIL** (build exit 0, test exit 65)
- Commit: 6fa3f3aa53de88eac38ccbf9aa96580157074d00
- Version: v1.7.2
- Simulator: iPad Air 13-inch (M4) (com.apple.CoreSimulator.SimRuntime.iOS-27-2)
- Steps: pick=success build=success test=success
- Run: https://github.com/Dreedxxz/Neko-Loader/actions/runs/50785642535
- Screenshots/logs: ui-test-results artifact on that run

## Failure lines
```
test.log:<unknown>:0: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : com.kdt.livecontainer.AAAAA11111 crashed
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:44: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertTrue failed - Missing element: install progress card
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:44: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertTrue failed - Missing element: install stage text
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:34: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : Element Target Application 'com.kdt.livecontainer.AAAAA11111' cannot request screenshot data because it does not exist
build.log:18 | + (instancetype)extensionWithIdentifier:(NSString *)identifier error:(NSError **)error;
build.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/LiveContainer/Tweaks/NSFileManager+GuestHooks.m:37:115: warning: undeclared selector 'hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:' [-Wundeclared-selector]
build.log:   37 |     swizzle(NSFileManager.class, @selector(createDirectoryAtPath:withIntermediateDirectories:attributes:error:), @selector(hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:));
```

## Log tail
```
    t =    89.20s     Checking existence of `"Installing Test Guest" StaticText` (retry 1)
    t =    90.20s     Checking existence of `"Installing Test Guest" StaticText` (retry 2)
    t =    90.20s Collecting debug information to assist test failure triage
/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:44: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertTrue failed - Missing element: install progress card
    t =    90.73s Waiting 8.0s for "Extracting IPA…" StaticText to exist
    t =    91.78s     Checking `Expect predicate `existsNoRetry == 1` for object "Extracting IPA…" StaticText`
    t =    91.79s         Checking existence of `"Extracting IPA…" StaticText`
    t =    91.79s         Capturing element debug description
    t =    92.75s     Checking `Expect predicate `existsNoRetry == 1` for object "Extracting IPA…" StaticText`
    t =    92.75s         Checking existence of `"Extracting IPA…" StaticText`
    t =    92.75s         Capturing element debug description
    t =    93.77s     Checking `Expect predicate `existsNoRetry == 1` for object "Extracting IPA…" StaticText`
    t =    93.77s         Checking existence of `"Extracting IPA…" StaticText`
    t =    93.77s         Capturing element debug description
    t =    94.82s     Checking `Expect predicate `existsNoRetry == 1` for object "Extracting IPA…" StaticText`
    t =    94.82s         Checking existence of `"Extracting IPA…" StaticText`
    t =    94.82s         Capturing element debug description
    t =    95.78s     Checking `Expect predicate `existsNoRetry == 1` for object "Extracting IPA…" StaticText`
    t =    95.78s         Checking existence of `"Extracting IPA…" StaticText`
    t =    95.79s         Capturing element debug description
    t =    96.74s     Checking `Expect predicate `existsNoRetry == 1` for object "Extracting IPA…" StaticText`
    t =    96.74s         Checking existence of `"Extracting IPA…" StaticText`
    t =    96.74s         Capturing element debug description
    t =    97.77s     Checking `Expect predicate `existsNoRetry == 1` for object "Extracting IPA…" StaticText`
    t =    97.77s         Checking existence of `"Extracting IPA…" StaticText`
    t =    97.77s         Capturing element debug description
    t =    98.74s     Checking `Expect predicate `existsNoRetry == 1` for object "Extracting IPA…" StaticText`
    t =    98.74s         Checking existence of `"Extracting IPA…" StaticText`
    t =    98.74s         Capturing element debug description
    t =    98.75s     Checking existence of `"Extracting IPA…" StaticText`
    t =    99.75s     Checking existence of `"Extracting IPA…" StaticText` (retry 1)
    t =   100.76s     Checking existence of `"Extracting IPA…" StaticText` (retry 2)
    t =   100.77s Collecting debug information to assist test failure triage
/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:44: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : XCTAssertTrue failed - Missing element: install stage text
/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:34: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : Element Target Application 'com.kdt.livecontainer.AAAAA11111' cannot request screenshot data because it does not exist
    t =   100.81s Tear Down
    t =   101.28s Checking for reports corresponding to termination of 1 app(s).
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' failed (121.472 seconds).
Test Suite 'NekoLoaderUITests' failed at 2026-12-21 11:17:15.216.
	 Executed 1 test, with 4 failures (0 unexpected) in 121.472 (121.478) seconds
Test Suite 'NekoLoaderUITests.xctest' failed at 2026-12-21 11:17:15.228.
	 Executed 1 test, with 4 failures (0 unexpected) in 121.472 (121.490) seconds
Test Suite 'All tests' failed at 2026-12-21 11:17:15.230.
	 Executed 1 test, with 4 failures (0 unexpected) in 121.472 (121.505) seconds
2026-12-21 11:18:10.612 xcodebuild[14083:46276] [MT] IDETestOperationsObserverDebug: 232.308 elapsed -- Testing started completed.
2026-12-21 11:18:10.612 xcodebuild[14083:46276] [MT] IDETestOperationsObserverDebug: 0.000 sec, +0.000 sec -- start
2026-12-21 11:18:10.612 xcodebuild[14083:46276] [MT] IDETestOperationsObserverDebug: 232.308 sec, +232.308 sec -- end

Test session results, code coverage, and logs:
	/Users/runner/work/Neko-Loader/Neko-Loader/TestResults.xcresult

Failing tests:
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()
	NekoLoaderUITests.testSmokeFlow()

** TEST EXECUTE FAILED **

Testing started
```
