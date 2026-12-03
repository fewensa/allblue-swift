// swift-tools-version: 5.9
import PackageDescription

let binaries: [Target] = [
    .binaryTarget(name: "ALLBlue", url: "https://github.com/fewensa/allblue/releases/download/v0.2.3/allblue-v0.2.3-apple-universal.xcframework.zip", checksum: "516e55b20e4864c1c239304bbc77453539dca81bf5a53824bced23a49f2dd0d0"),
    .binaryTarget(name: "ALLBlueHid", url: "https://github.com/fewensa/allblue/releases/download/v0.2.3/allblue-hid-v0.2.3-apple-universal.xcframework.zip", checksum: "a90ec3fbf8b205f5c2ea90fe35c64d401617e680b189969dd0143d8bba0f1899"),
]

func targets(_ name: String) -> [Target] {
    let apple = BuildSettingCondition.when(platforms: [.iOS, .macOS])
    var settings: [LinkerSetting] = [
        .linkedFramework("CoreFoundation", apple), .linkedFramework("IOKit", .when(platforms: [.macOS])),
        .linkedFramework("Foundation", apple), .linkedLibrary("objc", apple)
    ]
    if name == "ALLBlue" {
        settings += [.linkedFramework("CoreBluetooth", apple), .linkedFramework("ExternalAccessory", apple),
                     .linkedFramework("IOBluetooth", .when(platforms: [.macOS])), .linkedFramework("Security", apple)]
    }
    let dependencies: [Target.Dependency] = [.target(name: name + "Native")]
    let bridge = "C" + name
    return [
        .target(name: bridge, dependencies: dependencies, path: "Sources/" + bridge, linkerSettings: settings),
        .target(name: name, dependencies: [.target(name: bridge)], path: "Sources/" + name, resources: [.copy("PrivacyInfo.xcprivacy")]),
        .testTarget(name: name + "Tests", dependencies: [.target(name: name), .target(name: bridge)], path: "Tests/" + name + "Tests")
    ]
}

let package = Package(
    name: "ALLBlue",
    platforms: [.macOS(.v10_15), .iOS(.v13)],
    products: [.library(name: "ALLBlue", targets: ["ALLBlue"]),
               .library(name: "ALLBlueHid", targets: ["ALLBlueHid"])],
    targets: binaries.map {
        .binaryTarget(name: $0.name + "Native", url: $0.url!, checksum: $0.checksum!)
    } + targets("ALLBlue") + targets("ALLBlueHid")
)
