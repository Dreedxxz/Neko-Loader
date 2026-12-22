# UI smoke test — last run

- Result: **FAIL** (build exit 0, test pass1 exit 65, recorded pass2 exit 65)
- Commit: 8dff5231116decb4f9dc5acc6fa83affc12c0878
- Version: v1.7.2
- Simulator: iPad Air 11-inch (M2) (com.apple.CoreSimulator.SimRuntime.iOS-26-2)
- Steps: pick=success build=success test=success
- Run: https://github.com/Dreedxxz/Neko-Loader/actions/runs/50966017020
- Screenshots/logs: ui-test-results artifact on that run
- Screen recording: tests/last-run/recording.mp4 (19341253 bytes, also in the ui-test-results artifact)

## Failure lines
```
test.log:Launch attempt 1 did not reach foreground (state 1); retrying
test.log:Launch attempt 2 did not reach foreground (state 1); retrying
test.log:Launch attempt 3 did not reach foreground (state 1); retrying
test.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:65: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : failed: caught error: "Error Domain=NekoLoaderUITests Code=1 "App never reached foreground after 3 launches (state 1)" UserInfo={NSLocalizedDescription=App never reached foreground after 3 launches (state 1)}"
build.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/LiveContainer/Tweaks/NSFileManager+GuestHooks.m:37:115: warning: undeclared selector 'hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:' [-Wundeclared-selector]
build.log:   37 |     swizzle(NSFileManager.class, @selector(createDirectoryAtPath:withIntermediateDirectories:attributes:error:), @selector(hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:));
```

## Launch diagnostic
```
/Users/runner/work/_temp/e441d87a-0f3a-4b16-a953-2e49213ed48e.sh: line 21: timeout: command not found
```

## Crash logs (head)
```
== crashlogs/LiveContainer-2026-12-22-035117.ips
{"app_name":"LiveContainer","timestamp":"2026-12-22 03:51:17.00 +0000","app_version":"3.8.16","slice_uuid":"12091b7a-1e46-3668-ab29-b5e9ab37cece","build_version":"3.8.16","platform":7,"bundleID":"com.kdt.livecontainer.AAAAA11111","share_with_app_devs":0,"is_first_party":0,"bug_type":"309","os_version":"macOS 15.8.3 (24H241)","roots_installed":0,"name":"LiveContainer","incident_id":"4A6B24E9-D92C-4AE8-9505-E1141C2DFCA2"}
{
  "uptime" : 340,
  "procRole" : "Foreground",
  "version" : 2,
  "userID" : 501,
  "deployVersion" : 210,
  "modelCode" : "VirtualMac2,1",
  "coalitionID" : 928,
  "osVersion" : {
    "train" : "macOS 15.8.3",
    "build" : "24H241",
    "releaseType" : "User"
  },
  "captureTime" : "2026-12-22 03:51:14.4204 +0000",
  "codeSigningMonitor" : 0,
  "incident" : "4A6B24E9-D92C-4AE8-9505-E1141C2DFCA2",
  "pid" : 13134,
  "translated" : false,
  "cpuType" : "ARM-64",
  "roots_installed" : 0,
  "bug_type" : "309",
  "procLaunch" : "2026-12-22 03:51:12.3957 +0000",
  "procStartAbsTime" : 8320825572,
  "procExitAbsTime" : 8364939296,
  "procName" : "LiveContainer",
  "procPath" : "\/Users\/USER\/Library\/Developer\/CoreSimulator\/Devices\/EE713468-7623-4702-BCB7-5F450786DCC5\/data\/Containers\/Bundle\/Application\/F778F625-C13A-48CF-9B56-CE85BACEF2B2\/LiveContainer.app\/LiveContainer",
  "bundleInfo" : {"CFBundleShortVersionString":"3.8.16","CFBundleVersion":"3.8.16","CFBundleIdentifier":"com.kdt.livecontainer.AAAAA11111"},
  "storeInfo" : {"deviceIdentifierForVendor":"BC706A8D-D95E-5C6E-8D20-F2572E9FA67D","thirdParty":true},
  "parentProc" : "launchd_sim",
== crashlogs/LiveContainer-2026-12-22-035240.ips
{"app_name":"LiveContainer","timestamp":"2026-12-22 03:52:40.00 +0000","app_version":"3.8.16","slice_uuid":"12091b7a-1e46-3668-ab29-b5e9ab37cece","build_version":"3.8.16","platform":7,"bundleID":"com.kdt.livecontainer.AAAAA11111","share_with_app_devs":0,"is_first_party":0,"bug_type":"309","os_version":"macOS 15.8.3 (24H241)","roots_installed":0,"name":"LiveContainer","incident_id":"DC400E42-DE2C-480A-BCD7-B5F62E414781"}
{
  "uptime" : 430,
  "procRole" : "Foreground",
  "version" : 2,
  "userID" : 501,
  "deployVersion" : 210,
  "modelCode" : "VirtualMac2,1",
  "coalitionID" : 928,
  "osVersion" : {
    "train" : "macOS 15.8.3",
    "build" : "24H241",
    "releaseType" : "User"
  },
  "captureTime" : "2026-12-22 03:52:39.3793 +0000",
  "codeSigningMonitor" : 0,
  "incident" : "DC400E42-DE2C-480A-BCD7-B5F62E414781",
  "pid" : 17941,
  "translated" : false,
  "cpuType" : "ARM-64",
  "roots_installed" : 0,
  "bug_type" : "309",
  "procLaunch" : "2026-12-22 03:52:38.3542 +0000",
  "procStartAbsTime" : 10382800647,
  "procExitAbsTime" : 10406560072,
  "procName" : "LiveContainer",
  "procPath" : "\/Users\/USER\/Library\/Developer\/CoreSimulator\/Devices\/EE713468-7623-4702-BCB7-5F450786DCC5\/data\/Containers\/Bundle\/Application\/F778F625-C13A-48CF-9B56-CE85BACEF2B2\/LiveContainer.app\/LiveContainer",
  "bundleInfo" : {"CFBundleShortVersionString":"3.8.16","CFBundleVersion":"3.8.16","CFBundleIdentifier":"com.kdt.livecontainer.AAAAA11111"},
  "storeInfo" : {"deviceIdentifierForVendor":"BC706A8D-D95E-5C6E-8D20-F2572E9FA67D","thirdParty":true},
  "parentProc" : "launchd_sim",
== crashlogs/LiveContainer-2026-12-22-035407.ips
{"app_name":"LiveContainer","timestamp":"2026-12-22 03:54:07.00 +0000","app_version":"3.8.16","slice_uuid":"12091b7a-1e46-3668-ab29-b5e9ab37cece","build_version":"3.8.16","platform":7,"bundleID":"com.kdt.livecontainer.AAAAA11111","share_with_app_devs":0,"is_first_party":0,"bug_type":"309","os_version":"macOS 15.8.3 (24H241)","roots_installed":0,"name":"LiveContainer","incident_id":"F9330248-5FF8-47D0-9B3B-209D059C66FE"}
{
  "uptime" : 510,
  "procRole" : "Foreground",
  "version" : 2,
  "userID" : 501,
  "deployVersion" : 210,
  "modelCode" : "VirtualMac2,1",
  "coalitionID" : 928,
  "osVersion" : {
    "train" : "macOS 15.8.3",
    "build" : "24H241",
    "releaseType" : "User"
  },
  "captureTime" : "2026-12-22 03:54:05.3911 +0000",
  "codeSigningMonitor" : 0,
  "incident" : "F9330248-5FF8-47D0-9B3B-209D059C66FE",
```

## Log tail
```

2026-12-22 03:50:49.167 xcodebuild[11734:36292] [MT] IDERunDestination: Supported platforms for the buildables in the current scheme is empty.
Writing result bundle at path:
	/Users/runner/work/Neko-Loader/Neko-Loader/TestResults.xcresult

2026-12-22 03:50:49.208 xcodebuild[11734:36292] [MT] IDERunDestination: Supported platforms for the buildables in the current scheme is empty.
--- xcodebuild: WARNING: Using the first of multiple matching destinations:
{ platform:iOS Simulator, arch:arm64, id:EE713468-7623-4702-BCB7-5F450786DCC5, OS:26.2, name:iPad Air 11-inch (M2) }
{ platform:iOS Simulator, arch:x86_64, id:EE713468-7623-4702-BCB7-5F450786DCC5, OS:26.2, name:iPad Air 11-inch (M2) }
2026-12-22 03:50:53.876 xcodebuild[11734:36292] [MT] IDERunDestination: Supported platforms for the buildables in the current scheme is empty.
2026-12-22 03:51:01.116331+0000 NekoLoaderUITests-Runner[12648:38797] [Default] Running tests...
2026-12-22 03:51:01.191542+0000 NekoLoaderUITests-Runner[12648:38797] [UIKit App Config] Update the Info.plist: Launch screens will soon be required.
    t =      nans Interface orientation changed to Portrait
Test Suite 'All tests' started at 2026-12-22 03:51:07.920.
Test Suite 'NekoLoaderUITests.xctest' started at 2026-12-22 03:51:07.921.
Test Suite 'NekoLoaderUITests' started at 2026-12-22 03:51:07.921.
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' started.
    t =     0.00s Start Test at 2026-12-22 03:51:07.922
    t =     0.37s Set Up
    t =     0.39s     Open com.kdt.livecontainer.AAAAA11111
    t =     0.40s         Launch com.kdt.livecontainer.AAAAA11111
    t =     6.08s             Setting up automation session
    t =    66.12s             Wait for com.kdt.livecontainer.AAAAA11111 to idle
    t =    67.13s     Wait for com.kdt.livecontainer.AAAAA11111 to become Running Foreground
Launch attempt 1 did not reach foreground (state 1); retrying
    t =    87.14s     Terminate com.kdt.livecontainer.AAAAA11111:0
    t =    90.15s     Open com.kdt.livecontainer.AAAAA11111
    t =    90.15s         Launch com.kdt.livecontainer.AAAAA11111
    t =    90.68s             Setting up automation session
    t =   150.71s             Wait for com.kdt.livecontainer.AAAAA11111 to idle
    t =   151.72s     Wait for com.kdt.livecontainer.AAAAA11111 to become Running Foreground
Launch attempt 2 did not reach foreground (state 1); retrying
    t =   171.74s     Terminate com.kdt.livecontainer.AAAAA11111:0
    t =   174.75s     Open com.kdt.livecontainer.AAAAA11111
    t =   174.75s         Launch com.kdt.livecontainer.AAAAA11111
    t =   176.73s             Setting up automation session
    t =   236.75s             Wait for com.kdt.livecontainer.AAAAA11111 to idle
    t =   237.77s     Wait for com.kdt.livecontainer.AAAAA11111 to become Running Foreground
Launch attempt 3 did not reach foreground (state 1); retrying
    t =   257.79s     Terminate com.kdt.livecontainer.AAAAA11111:0
/Users/runner/work/Neko-Loader/Neko-Loader/src/NekoLoaderUITests/NekoLoaderUITests.swift:65: error: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : failed: caught error: "Error Domain=NekoLoaderUITests Code=1 "App never reached foreground after 3 launches (state 1)" UserInfo={NSLocalizedDescription=App never reached foreground after 3 launches (state 1)}"
<unknown>:0: -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow] : Test skipped: threw error "App never reached foreground after 3 launches (state 1)"
    t =   261.43s Tear Down
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' failed (261.537 seconds).
Test Suite 'NekoLoaderUITests' failed at 2026-12-22 03:55:29.459.
	 Executed 1 test, with 1 test skipped and 1 failure (1 unexpected) in 261.537 (261.538) seconds
Test Suite 'NekoLoaderUITests.xctest' failed at 2026-12-22 03:55:29.461.
	 Executed 1 test, with 1 test skipped and 1 failure (1 unexpected) in 261.537 (261.540) seconds
Test Suite 'All tests' failed at 2026-12-22 03:55:29.461.
	 Executed 1 test, with 1 test skipped and 1 failure (1 unexpected) in 261.537 (261.542) seconds
2026-12-22 03:55:56.167 xcodebuild[11734:36292] [MT] IDETestOperationsObserverDebug: 302.280 elapsed -- Testing started completed.
2026-12-22 03:55:56.170 xcodebuild[11734:36292] [MT] IDETestOperationsObserverDebug: 0.000 sec, +0.000 sec -- start
2026-12-22 03:55:56.170 xcodebuild[11734:36292] [MT] IDETestOperationsObserverDebug: 302.280 sec, +302.280 sec -- end

Test session results, code coverage, and logs:
	/Users/runner/work/Neko-Loader/Neko-Loader/TestResults.xcresult

** TEST EXECUTE FAILED **

Testing started
```
