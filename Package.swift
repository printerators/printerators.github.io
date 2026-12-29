// swift-tools-version: 6.3
import PackageDescription

// Every generator's model, in one package so Cadova is built once for all of them. Each generator in generators/<id>/
// has a model library, an executable named after its folder that `generate-customizer --product <id>` turns into the
// model its web page runs, and the model's tests. Cadova needs C++ interop on every target that imports it.
let cxx: [SwiftSetting] = [.interoperabilityMode(.Cxx)]
let cadova: Target.Dependency = .product(name: "Cadova", package: "Cadova")

struct Generator {
    let id: String          // folder in generators/, product name and the page's address
    let model: String       // the model library, in Sources/<model>
    let customizer: String  // the executable's module name, from Sources/Customizer

    var path: String { "generators/\(id)" }
    var product: Product { .executable(name: id, targets: [customizer]) }
    var targets: [Target] {
        [
            .target(name: model, dependencies: [cadova], path: "\(path)/Sources/\(model)", swiftSettings: cxx),
            .executableTarget(name: customizer, dependencies: [.target(name: model), cadova],
                              path: "\(path)/Sources/Customizer", swiftSettings: cxx),
            .testTarget(name: "\(model)Tests", dependencies: [.target(name: model), cadova],
                        path: "\(path)/Tests/\(model)Tests", swiftSettings: cxx),
        ]
    }
}

let generators = [
    Generator(id: "drawer-organizer", model: "Connectors", customizer: "DrawerOrganizer"),
    Generator(id: "desk-hooks", model: "Hook", customizer: "DeskHooks"),
    Generator(id: "pegboard-hooks", model: "Pegboard", customizer: "PegboardHooks"),
    Generator(id: "tiny-hooks", model: "TinyHook", customizer: "TinyHooks"),
    Generator(id: "egg-holder", model: "EggPlate", customizer: "EggHolder"),
]

let package = Package(
    name: "Printerators",
    platforms: [.macOS(.v15)],
    products: generators.map(\.product),
    dependencies: [
        .package(url: "https://github.com/tomasf/Cadova.git", from: "1.0.0"),
    ],
    targets: generators.flatMap(\.targets)
)
