#!/usr/bin/env python3
"""Genera DarkReset3016.xcodeproj/project.pbxproj a partir de los archivos reales.

Uso:  python3 tools/gen_pbxproj.py
"""
import hashlib
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROJECT_NAME = "DarkReset3016"
SOURCE_ROOT = "DarkReset3016"
XCODEPROJ = os.path.join(ROOT, PROJECT_NAME + ".xcodeproj")

FILE_TYPES = {
    ".swift": "sourcecode.swift",
    ".html": "text.html",
    ".css": "text.css",
    ".js": "sourcecode.javascript",
    ".png": "image.png",
    ".xcassets": "folder.assetcatalog",
    ".plist": "text.plist.xml",
}


def uid(seed: str) -> str:
    return hashlib.md5(("darkreset:" + seed).encode()).hexdigest()[:24].upper()


def file_type(name: str) -> str:
    for ext, kind in FILE_TYPES.items():
        if name.endswith(ext):
            return kind
    return "text"


def list_files(subdir: str):
    path = os.path.join(ROOT, SOURCE_ROOT, subdir)
    return sorted(os.listdir(path))


def main():
    groups = {
        "App": [("file", n) for n in list_files("App") if n.endswith(".swift")],
        "Core": [("file", n) for n in list_files("Core") if n.endswith(".swift")],
        "Reused3106": [("file", n) for n in list_files("Reused3106") if n.endswith(".swift")],
        "Web": [("file", n) for n in list_files("Web")],
        "Resources": [
            ("file", "Assets.xcassets"),
            ("file", "Info.plist"),
        ],
    }

    build_files = []      # (id, ref_id, name, phase)
    file_refs = []        # (id, name, filetype)
    group_entries = {}    # group -> [(ref_id, name)]

    for group, entries in groups.items():
        group_entries[group] = []
        for _, name in entries:
            ref_id = uid("ref:" + group + "/" + name)
            file_refs.append((ref_id, name, file_type(name)))
            group_entries[group].append((ref_id, name))

            if group == "Resources" and name == "Info.plist":
                continue  # INFOPLIST_FILE, no fase de build
            phase = "Resources" if (group == "Web" or name == "Assets.xcassets") else "Sources"
            bf_id = uid("build:" + group + "/" + name)
            build_files.append((bf_id, ref_id, name, phase))

    # ids fijos
    project_id = uid("project")
    target_id = uid("target")
    product_ref = uid("product")
    main_group = uid("group:main")
    products_group = uid("group:products")
    source_group = uid("group:source")
    frameworks_phase = uid("phase:frameworks")
    sources_phase = uid("phase:sources")
    resources_phase = uid("phase:resources")
    project_cfg_list = uid("cfglist:project")
    target_cfg_list = uid("cfglist:target")
    project_debug = uid("cfg:project:debug")
    project_release = uid("cfg:project:release")
    target_debug = uid("cfg:target:debug")
    target_release = uid("cfg:target:release")

    out = []
    w = out.append

    w("// !$*UTF8*$!")
    w("{")
    w("\tarchiveVersion = 1;")
    w("\tclasses = {")
    w("\t};")
    w("\tobjectVersion = 56;")
    w("\tobjects = {")
    w("")

    # PBXBuildFile
    w("/* Begin PBXBuildFile section */")
    for bf_id, ref_id, name, _phase in build_files:
        w("\t\t%s /* %s in %s */ = {isa = PBXBuildFile; fileRef = %s /* %s */; };" % (bf_id, name, "Resources" if name.endswith((".html", ".css", ".js", ".png", ".xcassets")) else "Sources", ref_id, name))
    w("/* End PBXBuildFile section */")
    w("")

    # PBXFileReference
    w("/* Begin PBXFileReference section */")
    w("\t\t%s /* %s.app */ = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = %s.app; sourceTree = BUILT_PRODUCTS_DIR; };" % (product_ref, PROJECT_NAME, PROJECT_NAME))
    for ref_id, name, ftype in file_refs:
        w("\t\t%s /* %s */ = {isa = PBXFileReference; lastKnownFileType = %s; path = %s; sourceTree = \"<group>\"; };" % (ref_id, name, ftype, name))
    w("/* End PBXFileReference section */")
    w("")

    # Frameworks
    w("/* Begin PBXFrameworksBuildPhase section */")
    w("\t\t%s /* Frameworks */ = {" % frameworks_phase)
    w("\t\t\tisa = PBXFrameworksBuildPhase;")
    w("\t\t\tbuildActionMask = 2147483647;")
    w("\t\t\tfiles = (")
    w("\t\t\t);")
    w("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    w("\t\t};")
    w("/* End PBXFrameworksBuildPhase section */")
    w("")

    # Groups
    w("/* Begin PBXGroup section */")
    w("\t\t%s = {" % main_group)
    w("\t\t\tisa = PBXGroup;")
    w("\t\t\tchildren = (")
    w("\t\t\t\t%s /* %s */," % (source_group, SOURCE_ROOT))
    w("\t\t\t\t%s /* Products */," % products_group)
    w("\t\t\t);")
    w("\t\t\tsourceTree = \"<group>\";")
    w("\t\t};")
    w("\t\t%s /* Products */ = {" % products_group)
    w("\t\t\tisa = PBXGroup;")
    w("\t\t\tchildren = (")
    w("\t\t\t\t%s /* %s.app */," % (product_ref, PROJECT_NAME))
    w("\t\t\t);")
    w("\t\t\tname = Products;")
    w("\t\t\tsourceTree = \"<group>\";")
    w("\t\t};")
    w("\t\t%s /* %s */ = {" % (source_group, SOURCE_ROOT))
    w("\t\t\tisa = PBXGroup;")
    w("\t\t\tchildren = (")
    for group in groups:
        w("\t\t\t\t%s /* %s */," % (uid("group:" + group), group))
    w("\t\t\t);")
    w("\t\t\tpath = %s;" % SOURCE_ROOT)
    w("\t\t\tsourceTree = \"<group>\";")
    w("\t\t};")
    for group, entries in group_entries.items():
        w("\t\t%s /* %s */ = {" % (uid("group:" + group), group))
        w("\t\t\tisa = PBXGroup;")
        w("\t\t\tchildren = (")
        for ref_id, name in entries:
            w("\t\t\t\t%s /* %s */," % (ref_id, name))
        w("\t\t\t);")
        w("\t\t\tpath = %s;" % group)
        w("\t\t\tsourceTree = \"<group>\";")
        w("\t\t};")
    w("/* End PBXGroup section */")
    w("")

    # Native target
    w("/* Begin PBXNativeTarget section */")
    w("\t\t%s /* %s */ = {" % (target_id, PROJECT_NAME))
    w("\t\t\tisa = PBXNativeTarget;")
    w("\t\t\tbuildConfigurationList = %s /* Build configuration list for PBXNativeTarget \"%s\" */;" % (target_cfg_list, PROJECT_NAME))
    w("\t\t\tbuildPhases = (")
    w("\t\t\t\t%s /* Sources */," % sources_phase)
    w("\t\t\t\t%s /* Frameworks */," % frameworks_phase)
    w("\t\t\t\t%s /* Resources */," % resources_phase)
    w("\t\t\t);")
    w("\t\t\tbuildRules = (")
    w("\t\t\t);")
    w("\t\t\tdependencies = (")
    w("\t\t\t);")
    w("\t\t\tname = %s;" % PROJECT_NAME)
    w("\t\t\tproductName = %s;" % PROJECT_NAME)
    w("\t\t\tproductReference = %s /* %s.app */;" % (product_ref, PROJECT_NAME))
    w("\t\t\tproductType = \"com.apple.product-type.application\";")
    w("\t\t};")
    w("/* End PBXNativeTarget section */")
    w("")

    # Project
    w("/* Begin PBXProject section */")
    w("\t\t%s /* Project object */ = {" % project_id)
    w("\t\t\tisa = PBXProject;")
    w("\t\t\tattributes = {")
    w("\t\t\t\tBuildIndependentTargetsInParallel = 1;")
    w("\t\t\t\tLastSwiftUpdateCheck = 1500;")
    w("\t\t\t\tLastUpgradeCheck = 1500;")
    w("\t\t\t\tTargetAttributes = {")
    w("\t\t\t\t\t%s = {" % target_id)
    w("\t\t\t\t\t\tCreatedOnToolsVersion = 15.0;")
    w("\t\t\t\t\t};")
    w("\t\t\t\t};")
    w("\t\t\t};")
    w("\t\t\tbuildConfigurationList = %s /* Build configuration list for PBXProject \"%s\" */;" % (project_cfg_list, PROJECT_NAME))
    w("\t\t\tcompatibilityVersion = \"Xcode 14.0\";")
    w("\t\t\tdevelopmentRegion = es;")
    w("\t\t\thasScannedForEncodings = 0;")
    w("\t\t\tknownRegions = (")
    w("\t\t\t\tes,")
    w("\t\t\t\ten,")
    w("\t\t\t\tBase,")
    w("\t\t\t);")
    w("\t\t\tmainGroup = %s;" % main_group)
    w("\t\t\tproductRefGroup = %s /* Products */;" % products_group)
    w("\t\t\tprojectDirPath = \"\";")
    w("\t\t\tprojectRoot = \"\";")
    w("\t\t\ttargets = (")
    w("\t\t\t\t%s /* %s */," % (target_id, PROJECT_NAME))
    w("\t\t\t);")
    w("\t\t};")
    w("/* End PBXProject section */")
    w("")

    # Resources phase
    w("/* Begin PBXResourcesBuildPhase section */")
    w("\t\t%s /* Resources */ = {" % resources_phase)
    w("\t\t\tisa = PBXResourcesBuildPhase;")
    w("\t\t\tbuildActionMask = 2147483647;")
    w("\t\t\tfiles = (")
    for bf_id, ref_id, name, phase in build_files:
        if phase == "Resources":
            w("\t\t\t\t%s /* %s in Resources */," % (bf_id, name))
    w("\t\t\t);")
    w("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    w("\t\t};")
    w("/* End PBXResourcesBuildPhase section */")
    w("")

    # Sources phase
    w("/* Begin PBXSourcesBuildPhase section */")
    w("\t\t%s /* Sources */ = {" % sources_phase)
    w("\t\t\tisa = PBXSourcesBuildPhase;")
    w("\t\t\tbuildActionMask = 2147483647;")
    w("\t\t\tfiles = (")
    for bf_id, ref_id, name, phase in build_files:
        if phase == "Sources":
            w("\t\t\t\t%s /* %s in Sources */," % (bf_id, name))
    w("\t\t\t);")
    w("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    w("\t\t};")
    w("/* End PBXSourcesBuildPhase section */")
    w("")

    # Build configurations
    project_common = """\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCLANG_ANALYZER_NONNULL = YES;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;
\t\t\t\tCLANG_WARN_BOOL_CONVERSION = YES;
\t\t\t\tCLANG_WARN_CONSTANT_CONVERSION = YES;
\t\t\t\tCLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
\t\t\t\tCLANG_WARN_UNREACHABLE_CODE = YES;
\t\t\t\tCOPY_PHASE_STRIP = NO;
\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;
\t\t\t\tGCC_C_LANGUAGE_STANDARD = gnu17;
\t\t\t\tGCC_NO_COMMON_BLOCKS = YES;
\t\t\t\tGCC_WARN_64_TO_32_BIT_CONVERSION = YES;
\t\t\t\tGCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
\t\t\t\tGCC_WARN_UNUSED_VARIABLE = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 16.0;
\t\t\t\tLOCALIZATION_PREFERS_STRING_CATALOGS = YES;
\t\t\t\tSDKROOT = iphoneos;
\t\t\t\tSWIFT_VERSION = 5.0;"""

    w("/* Begin XCBuildConfiguration section */")
    w("\t\t%s /* Debug */ = {" % project_debug)
    w("\t\t\tisa = XCBuildConfiguration;")
    w("\t\t\tbuildSettings = {")
    w(project_common)
    w("\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;")
    w("\t\t\t\tENABLE_TESTABILITY = YES;")
    w("\t\t\t\tGCC_OPTIMIZATION_LEVEL = 0;")
    w("\t\t\t\tGCC_PREPROCESSOR_DEFINITIONS = (")
    w("\t\t\t\t\t\"DEBUG=1\",")
    w("\t\t\t\t\t\"$(inherited)\",")
    w("\t\t\t\t);")
    w("\t\t\t\tONLY_ACTIVE_ARCH = YES;")
    w("\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;")
    w("\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = \"-Onone\";")
    w("\t\t\t};")
    w("\t\t\tname = Debug;")
    w("\t\t};")
    w("\t\t%s /* Release */ = {" % project_release)
    w("\t\t\tisa = XCBuildConfiguration;")
    w("\t\t\tbuildSettings = {")
    w(project_common)
    w("\t\t\t\tDEBUG_INFORMATION_FORMAT = \"dwarf-with-dsym\";")
    w("\t\t\t\tENABLE_NS_ASSERTIONS = NO;")
    w("\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;")
    w("\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = \"-O\";")
    w("\t\t\t\tVALIDATE_PRODUCT = YES;")
    w("\t\t\t};")
    w("\t\t\tname = Release;")
    w("\t\t};")

    target_common = """\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tGENERATE_INFOPLIST_FILE = NO;
\t\t\t\tINFOPLIST_FILE = DarkReset3016/Resources/Info.plist;
\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (
\t\t\t\t\t\"$(inherited)\",
\t\t\t\t\t\"@executable_path/Frameworks\",
\t\t\t\t);
\t\t\t\tMARKETING_VERSION = 1.0.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.darkreset.3016;
\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = \"1,2\";"""

    w("\t\t%s /* Debug */ = {" % target_debug)
    w("\t\t\tisa = XCBuildConfiguration;")
    w("\t\t\tbuildSettings = {")
    w(target_common)
    w("\t\t\t};")
    w("\t\t\tname = Debug;")
    w("\t\t};")
    w("\t\t%s /* Release */ = {" % target_release)
    w("\t\t\tisa = XCBuildConfiguration;")
    w("\t\t\tbuildSettings = {")
    w(target_common)
    w("\t\t\t};")
    w("\t\t\tname = Release;")
    w("\t\t};")
    w("/* End XCBuildConfiguration section */")
    w("")

    # Configuration lists
    w("/* Begin XCConfigurationList section */")
    w("\t\t%s /* Build configuration list for PBXProject \"%s\" */ = {" % (project_cfg_list, PROJECT_NAME))
    w("\t\t\tisa = XCConfigurationList;")
    w("\t\t\tbuildConfigurations = (")
    w("\t\t\t\t%s /* Debug */," % project_debug)
    w("\t\t\t\t%s /* Release */," % project_release)
    w("\t\t\t);")
    w("\t\t\tdefaultConfigurationIsVisible = 0;")
    w("\t\t\tdefaultConfigurationName = Release;")
    w("\t\t};")
    w("\t\t%s /* Build configuration list for PBXNativeTarget \"%s\" */ = {" % (target_cfg_list, PROJECT_NAME))
    w("\t\t\tisa = XCConfigurationList;")
    w("\t\t\tbuildConfigurations = (")
    w("\t\t\t\t%s /* Debug */," % target_debug)
    w("\t\t\t\t%s /* Release */," % target_release)
    w("\t\t\t);")
    w("\t\t\tdefaultConfigurationIsVisible = 0;")
    w("\t\t\tdefaultConfigurationName = Release;")
    w("\t\t};")
    w("/* End XCConfigurationList section */")
    w("\t};")
    w("\trootObject = %s /* Project object */;" % project_id)
    w("}")

    os.makedirs(XCODEPROJ, exist_ok=True)
    path = os.path.join(XCODEPROJ, "project.pbxproj")
    with open(path, "w") as handle:
        handle.write("\n".join(out) + "\n")
    print("wrote", path, "sources:", sum(1 for b in build_files if b[3] == "Sources"), "resources:", sum(1 for b in build_files if b[3] == "Resources"))


if __name__ == "__main__":
    main()
