# UI smoke test — last run

- Result: **FAIL** (build exit 0, test pass1 exit 0, recorded pass2 exit 65)
- Commit: 3a7674ab747e068e9c7587492119b8372cc30519
- Version: v1.7.2
- Simulator: iPad Air 11-inch (M2) (com.apple.CoreSimulator.SimRuntime.iOS-26-2)
- Steps: pick=success build=success test=success
- Run: https://github.com/Dreedxxz/Neko-Loader/actions/runs/50982047310
- Screenshots/logs: ui-test-results artifact on that run
- Screen recording: tests/last-run/recording.mp4 (19022117 bytes, also in the ui-test-results artifact)

## Failure lines
```
test.log:Launch attempt 1 did not reach foreground (state 1); retrying
build.log:/Users/runner/work/Neko-Loader/Neko-Loader/src/LiveContainer/Tweaks/NSFileManager+GuestHooks.m:37:115: warning: undeclared selector 'hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:' [-Wundeclared-selector]
build.log:   37 |     swizzle(NSFileManager.class, @selector(createDirectoryAtPath:withIntermediateDirectories:attributes:error:), @selector(hook_createDirectoryAtPath:withIntermediateDirectories:attributes:error:));
```

## Launch diagnostic
```
/Users/runner/work/_temp/bc6b8ea4-90d0-4eea-99dc-8f107a724634.sh: line 21: timeout: command not found
```

## Crash logs (head)
```
== crashlogs/LiveContainer-2026-12-22-054413.ips
{"app_name":"LiveContainer","timestamp":"2026-12-22 05:44:13.00 +0000","app_version":"3.8.16","slice_uuid":"12091b7a-1e46-3668-ab29-b5e9ab37cece","build_version":"3.8.16","platform":7,"bundleID":"com.kdt.livecontainer.AAAAA11111","share_with_app_devs":0,"is_first_party":0,"bug_type":"309","os_version":"macOS 15.8.3 (24H241)","roots_installed":0,"name":"LiveContainer","incident_id":"43DDE994-7A66-41D7-8DC7-EE24F5415CC0"}
{
  "uptime" : 690,
  "procRole" : "Foreground",
  "version" : 2,
  "userID" : 501,
  "deployVersion" : 210,
  "modelCode" : "VirtualMac2,1",
  "coalitionID" : 921,
  "osVersion" : {
    "train" : "macOS 15.8.3",
    "build" : "24H241",
    "releaseType" : "User"
  },
  "captureTime" : "2026-12-22 05:44:06.3373 +0000",
  "codeSigningMonitor" : 0,
  "incident" : "43DDE994-7A66-41D7-8DC7-EE24F5415CC0",
  "pid" : 19901,
  "translated" : false,
  "cpuType" : "ARM-64",
  "roots_installed" : 0,
  "bug_type" : "309",
  "procLaunch" : "2026-12-22 05:43:59.7609 +0000",
  "procStartAbsTime" : 16537119458,
  "procExitAbsTime" : 16693484158,
  "procName" : "LiveContainer",
  "procPath" : "\/Users\/USER\/Library\/Developer\/CoreSimulator\/Devices\/EE713468-7623-4702-BCB7-5F450786DCC5\/data\/Containers\/Bundle\/Application\/541556AC-F970-459D-A8E4-881A60BA9A35\/LiveContainer.app\/LiveContainer",
  "bundleInfo" : {"CFBundleShortVersionString":"3.8.16","CFBundleVersion":"3.8.16","CFBundleIdentifier":"com.kdt.livecontainer.AAAAA11111"},
  "storeInfo" : {"deviceIdentifierForVendor":"BC706A8D-D95E-5C6E-8D20-F2572E9FA67D","thirdParty":true},
  "parentProc" : "launchd_sim",
== crashlogs/LiveContainer-2026-12-22-054556.ips
{"app_name":"LiveContainer","timestamp":"2026-12-22 05:45:56.00 +0000","app_version":"3.8.16","slice_uuid":"12091b7a-1e46-3668-ab29-b5e9ab37cece","build_version":"3.8.16","platform":7,"bundleID":"com.kdt.livecontainer.AAAAA11111","share_with_app_devs":0,"is_first_party":0,"bug_type":"309","os_version":"macOS 15.8.3 (24H241)","roots_installed":0,"name":"LiveContainer","incident_id":"7029FA73-42E5-4559-85B2-EAC15C5F1422"}
{
  "uptime" : 790,
  "procRole" : "Foreground",
  "version" : 2,
  "userID" : 501,
  "deployVersion" : 210,
  "modelCode" : "VirtualMac2,1",
  "coalitionID" : 921,
  "osVersion" : {
    "train" : "macOS 15.8.3",
    "build" : "24H241",
    "releaseType" : "User"
  },
  "captureTime" : "2026-12-22 05:45:45.9408 +0000",
  "codeSigningMonitor" : 0,
  "incident" : "7029FA73-42E5-4559-85B2-EAC15C5F1422",
  "pid" : 23545,
  "translated" : false,
  "cpuType" : "ARM-64",
  "roots_installed" : 0,
  "bug_type" : "309",
  "procLaunch" : "2026-12-22 05:45:35.1903 +0000",
  "procStartAbsTime" : 18827190783,
  "procExitAbsTime" : 18920459804,
  "procName" : "LiveContainer",
  "procPath" : "\/Users\/USER\/Library\/Developer\/CoreSimulator\/Devices\/EE713468-7623-4702-BCB7-5F450786DCC5\/data\/Containers\/Bundle\/Application\/541556AC-F970-459D-A8E4-881A60BA9A35\/LiveContainer.app\/LiveContainer",
  "bundleInfo" : {"CFBundleShortVersionString":"3.8.16","CFBundleVersion":"3.8.16","CFBundleIdentifier":"com.kdt.livecontainer.AAAAA11111"},
  "storeInfo" : {"deviceIdentifierForVendor":"BC706A8D-D95E-5C6E-8D20-F2572E9FA67D","thirdParty":true},
  "parentProc" : "launchd_sim",
== crashlogs/LiveContainer-2026-12-22-054643.ips
{"app_name":"LiveContainer","timestamp":"2026-12-22 05:46:43.00 +0000","app_version":"3.8.16","slice_uuid":"12091b7a-1e46-3668-ab29-b5e9ab37cece","build_version":"3.8.16","platform":7,"bundleID":"com.kdt.livecontainer.AAAAA11111","share_with_app_devs":0,"is_first_party":0,"bug_type":"309","os_version":"macOS 15.8.3 (24H241)","roots_installed":0,"name":"LiveContainer","incident_id":"95565E50-50FD-4613-A58E-35A610101F50"}
{
  "uptime" : 850,
  "procRole" : "Foreground",
  "version" : 2,
  "userID" : 501,
  "deployVersion" : 210,
  "modelCode" : "VirtualMac2,1",
  "coalitionID" : 921,
  "osVersion" : {
    "train" : "macOS 15.8.3",
    "build" : "24H241",
    "releaseType" : "User"
  },
  "captureTime" : "2026-12-22 05:46:41.9546 +0000",
  "codeSigningMonitor" : 0,
  "incident" : "95565E50-50FD-4613-A58E-35A610101F50",
```

## Log tail
```
Command line invocation:
    /Applications/Xcode_26.0.1.app/Contents/Developer/usr/bin/xcodebuild test-without-building -xctestrun DerivedData/Build/Products/NekoUITests_iphonesimulator26.0-arm64.xctestrun -destination "platform=iOS Simulator,id=EE713468-7623-4702-BCB7-5F450786DCC5" -resultBundlePath TestResults.xcresult CODE_SIGNING_ALLOWED=NO

Build settings from command line:
    CODE_SIGNING_ALLOWED = NO

2026-12-22 05:43:06.451 xcodebuild[17303:50971] [MT] IDERunDestination: Supported platforms for the buildables in the current scheme is empty.
Writing result bundle at path:
	/Users/runner/work/Neko-Loader/Neko-Loader/TestResults.xcresult

2026-12-22 05:43:06.559 xcodebuild[17303:50971] [MT] IDERunDestination: Supported platforms for the buildables in the current scheme is empty.
--- xcodebuild: WARNING: Using the first of multiple matching destinations:
{ platform:iOS Simulator, arch:arm64, id:EE713468-7623-4702-BCB7-5F450786DCC5, OS:26.2, name:iPad Air 11-inch (M2) }
{ platform:iOS Simulator, arch:x86_64, id:EE713468-7623-4702-BCB7-5F450786DCC5, OS:26.2, name:iPad Air 11-inch (M2) }
2026-12-22 05:43:15.929 xcodebuild[17303:50971] [MT] IDERunDestination: Supported platforms for the buildables in the current scheme is empty.
2026-12-22 05:43:32.151948+0000 NekoLoaderUITests-Runner[19246:56065] [Default] Running tests...
2026-12-22 05:43:32.334915+0000 NekoLoaderUITests-Runner[19246:56065] [UIKit App Config] Update the Info.plist: Launch screens will soon be required.
2026-12-22 05:43:32.344060+0000 NekoLoaderUITests-Runner[19246:56624] [General] Failed to send CA Event for app launch measurements for ca_event_type: 0 event_name: com.apple.app_launch_measurement.FirstFramePresentationMetric
2026-12-22 05:43:32.387978+0000 NekoLoaderUITests-Runner[19246:56630] [General] Failed to send CA Event for app launch measurements for ca_event_type: 1 event_name: com.apple.app_launch_measurement.ExtendedLaunchMetrics
    t =      nans Interface orientation changed to Portrait
Test Suite 'All tests' started at 2026-12-22 05:43:48.284.
Test Suite 'NekoLoaderUITests.xctest' started at 2026-12-22 05:43:48.286.
Test Suite 'NekoLoaderUITests' started at 2026-12-22 05:43:48.286.
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' started.
    t =     0.00s Start Test at 2026-12-22 05:43:48.287
    t =     1.50s Set Up
    t =     1.51s     Open com.kdt.livecontainer.AAAAA11111
    t =     1.51s         Launch com.kdt.livecontainer.AAAAA11111
    t =    17.10s             Setting up automation session
    t =    77.18s             Wait for com.kdt.livecontainer.AAAAA11111 to idle
    t =    78.22s     Wait for com.kdt.livecontainer.AAAAA11111 to become Running Foreground
Launch attempt 1 did not reach foreground (state 1); retrying
    t =    98.24s     Terminate com.kdt.livecontainer.AAAAA11111:0
    t =   101.25s     Open com.kdt.livecontainer.AAAAA11111
    t =   101.25s         Launch com.kdt.livecontainer.AAAAA11111
XCTExpectFailure: matcher accepted Assertion Failure: Failed to get background assertion for target app with pid 0: Timed out while acquiring background assertion.
NekoLoaderUITests.swift:51: Expected failure in -[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]: Failed to get background assertion for target app with pid 0: Timed out while acquiring background assertion.Reason: (Simulator launch assertion flake (attempt 2))
    t =   129.01s Tear Down
Test Case '-[NekoLoaderUITests.NekoLoaderUITests testSmokeFlow]' passed (129.494 seconds).
Test Suite 'NekoLoaderUITests' passed at 2026-12-22 05:45:57.782.
	 Executed 1 test, with 0 failures (0 unexpected) in 129.494 (129.496) seconds
Test Suite 'NekoLoaderUITests.xctest' passed at 2026-12-22 05:45:57.783.
	 Executed 1 test, with 0 failures (0 unexpected) in 129.494 (129.497) seconds
Test Suite 'All tests' passed at 2026-12-22 05:45:57.784.
	 Executed 1 test, with 0 failures (0 unexpected) in 129.494 (129.500) seconds
2026-12-22 05:45:59.509 xcodebuild[17303:50971] [MT] IDETestOperationsObserverDebug: 163.358 elapsed -- Testing started completed.
2026-12-22 05:45:59.509 xcodebuild[17303:50971] [MT] IDETestOperationsObserverDebug: 0.000 sec, +0.000 sec -- start
2026-12-22 05:45:59.509 xcodebuild[17303:50971] [MT] IDETestOperationsObserverDebug: 163.358 sec, +163.358 sec -- end

Test session results, code coverage, and logs:
	/Users/runner/work/Neko-Loader/Neko-Loader/TestResults.xcresult

** TEST EXECUTE SUCCEEDED **

Testing started
```
