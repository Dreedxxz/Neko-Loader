#!/usr/bin/env python3
"""CI-only: add a NekoLoaderUITests XCUITest target to a patched
LiveContainer checkout, plus a seed hook so menus have a guest card
and a source to tap.

Usage (from repo root, after patches/apply_neko.py):
    python3 tests/add_uitest_target.py <path-to-livecontainer-checkout>

This never runs in the release build. The seed hook only activates
when the NEKO_UI_TEST_SEED=1 launch environment is set by the UI
tests, and it is not present in the shipped IPA at all because the
release workflow does not run this script.
"""
import pathlib
import re
import shutil
import sys

root = pathlib.Path(sys.argv[1])
repo = pathlib.Path(__file__).resolve().parent.parent

APP_TARGET = "17DCE99C2C7067EC00731D42"  # LiveContainer app target


def oid(n):
    return f"EC{n:022X}"


# Deterministic object IDs (24 hex chars, EC-prefixed).
FILE_REF = oid(1)       # NekoLoaderUITests.swift
BUILD_FILE = oid(2)     # swift in Sources
GROUP = oid(3)          # NekoLoaderUITests group
SOURCES_PHASE = oid(4)
FRAMEWORKS_PHASE = oid(5)
RESOURCES_PHASE = oid(6)
TARGET = oid(7)         # NekoLoaderUITests target
PRODUCT_REF = oid(8)    # NekoLoaderUITests.xctest
CONFIG_DEBUG = oid(9)
CONFIG_RELEASE = oid(0xA)
CONFIG_LIST = oid(0xB)
PROXY = oid(0xC)        # PBXContainerItemProxy -> app target
DEPENDENCY = oid(0xD)   # PBXTargetDependency

# --- Copy test sources into the checkout ---
dest = root / "NekoLoaderUITests"
dest.mkdir(exist_ok=True)
shutil.copy(repo / "tests/NekoLoaderUITests/NekoLoaderUITests.swift",
            dest / "NekoLoaderUITests.swift")
print("copied UI test sources")

# --- Seed hook (CI-only source change, env-gated) ---
app_swift = root / "LiveContainerSwiftUI/App/LiveContainerSwiftUIApp.swift"
text = app_swift.read_text()
anchor = "    init() {\n        let fm = FileManager()"
if "NekoUITestSeed" not in text:
    if anchor not in text:
        raise SystemExit("seed anchor not found in LiveContainerSwiftUIApp.swift")
    text = text.replace(
        anchor,
        "    init() {\n        NekoUITestSeed.seedIfNeeded()\n        let fm = FileManager()",
        1)
    text += '''

// MARK: - UI test seed (CI only, injected by tests/add_uitest_target.py)

enum NekoUITestSeed {
    static func seedIfNeeded() {
        guard ProcessInfo.processInfo.environment["NEKO_UI_TEST_SEED"] == "1"
        else { return }
        let fm = FileManager.default
        guard let docs = fm.urls(for: .documentDirectory,
                                 in: .userDomainMask).last else { return }
        // One fake guest app card for the three-dot / long-press menus.
        let guest = docs.appendingPathComponent("Applications/TestGuest.app")
        try? fm.createDirectory(at: guest, withIntermediateDirectories: true)
        let info: [String: Any] = [
            "CFBundleDisplayName": "Test Guest",
            "CFBundleName": "TestGuest",
            "CFBundleIdentifier": "com.neko.testguest",
            "CFBundleExecutable": "TestGuest",
            "CFBundleShortVersionString": "1.0",
            "CFBundleVersion": "1",
            "CFBundlePackageType": "APPL",
            "MinimumOSVersion": "15.0",
        ]
        if let data = try? PropertyListSerialization.data(
            fromPropertyList: info, format: .xml, options: 0) {
            try? data.write(to: guest.appendingPathComponent("Info.plist"))
        }
        let exe = guest.appendingPathComponent("TestGuest")
        if !fm.fileExists(atPath: exe.path) {
            fm.createFile(atPath: exe.path, contents: Data())
        }
        // One local test source for the per-source page.
        let sourceJSON = """
        {"name":"Neko Test Source","identifier":"com.neko.testsource",
         "subtitle":"UI test catalog","apps":[
          {"name":"Catalog Test App","bundleIdentifier":"com.neko.catalog",
           "developerName":"Neko","subtitle":"Smoke test app",
           "version":"1.0","versionDate":"2026-12-21",
           "downloadURL":"https://example.com/catalog-test-app.ipa",
           "size":12345}]}
        """
        let sourceFile = docs.appendingPathComponent("neko-test-source.json")
        try? sourceJSON.write(to: sourceFile, atomically: true,
                              encoding: .utf8)
        UserDefaults.standard.set([sourceFile.path],
                                  forKey: "LCAltStoreSourceURLs")
        // Simulated install feedback (v1.7.2): a real guest install
        // cannot run in the simulator (signing/entitlements), so drive
        // the real feedback card through installing -> success states.
        // Timing (run 50785642535 failure): the old 1.5s->5s window
        // was missed entirely — the test's first query can land
        // seconds after App init, and the success card auto-dismisses
        // 10s after succeed(), so sequential waits burned the whole
        // window. Keep installing visible ~14s and succeed at 16s;
        // the test polls for either phase instead of waiting in
        // sequence.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            Task { @MainActor in
                NekoInstallFeedbackModel.shared.begin(name: "Test Guest")
                NekoInstallFeedbackModel.shared.updateInstall(progress: 0.42)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 9) {
            Task { @MainActor in
                NekoInstallFeedbackModel.shared.updateInstall(progress: 0.85)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 16) {
            Task { @MainActor in
                NekoInstallFeedbackModel.shared.succeed(
                    name: "Test Guest", isUpdate: false,
                    relativePath: "TestGuest.app", icon: nil,
                    warning: nil, showHomeButton: true)
            }
        }
    }
}
'''
    app_swift.write_text(text)
    print("injected UI test seed hook")

# --- Simulator launch guard (CI only) ---
# Run 50966017020 crash ips: EXC_CRASH/SIGABRT at launch, dyld
# refusing Frameworks/ZSign.dylib ("not an allowed developer
# library", code signature invalid) when SideStoreSupport is
# dlopen'ed in the unsigned simulator build
# (CODE_SIGNING_ALLOWED=NO). On device SideStore signs the app
# and ZSign loads fine, so this is simulator/unsigned specific.
# CI-only fix: skip the SideStoreSupport and TweakLoader dlopens
# on the simulator so the UI tap-through can run. Guest launch
# and signing stay UNTESTED in the simulator. Release builds
# never run this script, so shipped behavior is unchanged.
bootstrap = root / "LiveContainer/LCBootstrap.m"
btext = bootstrap.read_text()
if "NekoUITestSimulatorGuard" not in btext:
    pattern = re.compile(
        r'(?m)^([ \t]*)((?:void\* \w+ = )?dlopen\([^\n]*'
        r'(?:SideStoreSupport|TweakLoader)'
        r'[^\n]*\);)$')
    btext, count = pattern.subn(
        r'\1#if !TARGET_OS_SIMULATOR /* NekoUITestSimulatorGuard */'
        r'\n\1\2\n\1#endif', btext)
    if count == 0:
        raise SystemExit("no SideStoreSupport/TweakLoader dlopen "
                         "found in LCBootstrap.m to guard")
    bootstrap.write_text(btext)
    print(f"guarded {count} dlopen(s) for simulator in LCBootstrap.m")

# --- pbxproj: add the UI test target ---
pbx_path = root / "LiveContainer.xcodeproj/project.pbxproj"
pbx = pbx_path.read_text()
if "NekoLoaderUITests" in pbx:
    print("UI test target already present, skipping pbxproj")
    sys.exit(0)
for n in range(1, 0xE):
    if oid(n) in pbx:
        raise SystemExit(f"object id collision: {oid(n)}")


def insert_before(marker, block):
    global pbx
    if marker not in pbx:
        raise SystemExit(f"pbxproj marker not found: {marker}")
    pbx = pbx.replace(marker, block + marker, 1)


insert_before("/* End PBXBuildFile section */", f"""\t\t{BUILD_FILE} /* NekoLoaderUITests.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {FILE_REF} /* NekoLoaderUITests.swift */; }};
""")

insert_before("/* End PBXContainerItemProxy section */", f"""\t\t{PROXY} /* PBXContainerItemProxy */ = {{
\t\t\tisa = PBXContainerItemProxy;
\t\t\tcontainerPortal = 17DCE9952C7067EC00731D42 /* Project object */;
\t\t\tproxyType = 1;
\t\t\tremoteGlobalIDString = {APP_TARGET};
\t\t\tremoteInfo = LiveContainer;
\t\t}};
""")

insert_before("/* End PBXFileReference section */", f"""\t\t{FILE_REF} /* NekoLoaderUITests.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = NekoLoaderUITests.swift; sourceTree = "<group>"; }};
\t\t{PRODUCT_REF} /* NekoLoaderUITests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = NekoLoaderUITests.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};
""")

insert_before("/* End PBXFrameworksBuildPhase section */", f"""\t\t{FRAMEWORKS_PHASE} /* Frameworks */ = {{
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
""")

insert_before("/* End PBXGroup section */", f"""\t\t{GROUP} /* NekoLoaderUITests */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{FILE_REF} /* NekoLoaderUITests.swift */,
\t\t\t);
\t\t\tpath = NekoLoaderUITests;
\t\t\tsourceTree = "<group>";
\t\t}};
""")
# Main group children + Products children.
pbx = pbx.replace("\t\t\t\t17780D3B2E1C02420077E636 /* litehook */,\n",
                  "\t\t\t\t17780D3B2E1C02420077E636 /* litehook */,\n"
                  f"\t\t\t\t{GROUP} /* NekoLoaderUITests */,\n", 1)
pbx = pbx.replace("\t\t\t\t17E23DDF2F443A9300C55733 /* ShareExtension.appex */,\n",
                  "\t\t\t\t17E23DDF2F443A9300C55733 /* ShareExtension.appex */,\n"
                  f"\t\t\t\t{PRODUCT_REF} /* NekoLoaderUITests.xctest */,\n", 1)

insert_before("/* End PBXNativeTarget section */", f"""\t\t{TARGET} /* NekoLoaderUITests */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {CONFIG_LIST} /* Build configuration list for PBXNativeTarget "NekoLoaderUITests" */;
\t\t\tbuildPhases = (
\t\t\t\t{SOURCES_PHASE} /* Sources */,
\t\t\t\t{FRAMEWORKS_PHASE} /* Frameworks */,
\t\t\t\t{RESOURCES_PHASE} /* Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t\t{DEPENDENCY} /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = NekoLoaderUITests;
\t\t\tproductName = NekoLoaderUITests;
\t\t\tproductReference = {PRODUCT_REF} /* NekoLoaderUITests.xctest */;
\t\t\tproductType = "com.apple.product-type.bundle.ui-testing";
\t\t}};
""")

insert_before("/* End PBXResourcesBuildPhase section */", f"""\t\t{RESOURCES_PHASE} /* Resources */ = {{
\t\t\tisa = PBXResourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
""")

insert_before("/* End PBXSourcesBuildPhase section */", f"""\t\t{SOURCES_PHASE} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t\t{BUILD_FILE} /* NekoLoaderUITests.swift in Sources */,
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
""")

insert_before("/* End PBXTargetDependency section */", f"""\t\t{DEPENDENCY} /* PBXTargetDependency */ = {{
\t\t\tisa = PBXTargetDependency;
\t\t\ttarget = {APP_TARGET} /* LiveContainer */;
\t\t\ttargetProxy = {PROXY} /* PBXContainerItemProxy */;
\t\t}};
""")

settings = """\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.5;
\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (
\t\t\t\t\t"$(inherited)",
\t\t\t\t\t"@executable_path/Frameworks",
\t\t\t\t\t"@loader_path/Frameworks",
\t\t\t\t);
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.kdt.livecontainer.uitests;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t\tTEST_TARGET_NAME = LiveContainer;
"""
insert_before("/* End XCBuildConfiguration section */", f"""\t\t{CONFIG_DEBUG} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
{settings}\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{CONFIG_RELEASE} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
{settings}\t\t\t}};
\t\t\tname = Release;
\t\t}};
""")

insert_before("/* End XCConfigurationList section */", f"""\t\t{CONFIG_LIST} /* Build configuration list for PBXNativeTarget "NekoLoaderUITests" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{CONFIG_DEBUG} /* Debug */,
\t\t\t\t{CONFIG_RELEASE} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
""")

# Project targets list + TargetAttributes.
pbx = pbx.replace("\t\t\t\t17E23DDE2F443A9300C55733 /* ShareExtension */,\n\t\t\t);\n",
                  "\t\t\t\t17E23DDE2F443A9300C55733 /* ShareExtension */,\n"
                  f"\t\t\t\t{TARGET} /* NekoLoaderUITests */,\n\t\t\t);\n", 1)
pbx = pbx.replace("\t\t\t\tTargetAttributes = {\n",
                  "\t\t\t\tTargetAttributes = {\n"
                  f"\t\t\t\t\t{TARGET} = {{\n"
                  "\t\t\t\t\t\tCreatedOnToolsVersion = 26.0;\n"
                  f"\t\t\t\t\t\tTestTargetID = {APP_TARGET};\n"
                  "\t\t\t\t\t};\n", 1)

pbx_path.write_text(pbx)
print("added NekoLoaderUITests target to project.pbxproj")

# --- Scheme with a TestAction for the new target ---
scheme = f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1620"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES"
      buildArchitectures = "Automatic">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "NO"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{APP_TARGET}"
               BuildableName = "LiveContainer.app"
               BlueprintName = "LiveContainer"
               ReferencedContainer = "container:LiveContainer.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "NO"
            buildForProfiling = "NO"
            buildForArchiving = "NO"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{TARGET}"
               BuildableName = "NekoLoaderUITests.xctest"
               BlueprintName = "NekoLoaderUITests"
               ReferencedContainer = "container:LiveContainer.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
         <TestableReference
            skipped = "NO"
            parallelizable = "NO">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{TARGET}"
               BuildableName = "NekoLoaderUITests.xctest"
               BlueprintName = "NekoLoaderUITests"
               ReferencedContainer = "container:LiveContainer.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{APP_TARGET}"
            BuildableName = "LiveContainer.app"
            BlueprintName = "LiveContainer"
            ReferencedContainer = "container:LiveContainer.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{APP_TARGET}"
            BuildableName = "LiveContainer.app"
            BlueprintName = "LiveContainer"
            ReferencedContainer = "container:LiveContainer.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
'''
scheme_path = (root / "LiveContainer.xcodeproj/xcshareddata/xcschemes"
               / "NekoUITests.xcscheme")
scheme_path.write_text(scheme)
print("wrote NekoUITests scheme")
