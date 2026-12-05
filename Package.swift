// swift-tools-version: 5.9
import PackageDescription

let binaries: [Target] = [
    .binaryTarget(name: "ALLBlue", url: "https://github.com/fewensa/allblue/releases/download/v0.2.7/allblue-v0.2.7-apple-universal.xcframework.zip", checksum: "0c6ec6372757f5ae714258fade7d3f5c5d34dbe6f93740a4b8cd991702b2392b"),
    .binaryTarget(name: "ALLBlueHid", url: "https://github.com/fewensa/allblue/releases/download/v0.2.7/allblue-hid-v0.2.7-apple-universal.xcframework.zip", checksum: "c4b8e3a696d868bca78f695f1ef5479e974c21b570a4d7d8d9bf08d37064cc31"),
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
