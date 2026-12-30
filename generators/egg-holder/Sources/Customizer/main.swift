import Cadova
import EggPlate

await Project(options: .format3D(.stl)) {
    Metadata(
        title: "Egg holder",
        description: "A tray that holds eggs upright, with as many holes as fit its size.",
        license: "MIT"
    )

    @Parameter("Width", in: 50...250, step: 1, unit: "mm", description: "Across the tray. The holes follow: each needs 46 mm. Wider trays get a thicker plate, so they stay flat.")
    var width = 138.0

    @Parameter("Length", in: 50...300, step: 1, unit: "mm", description: "Along the tray. Check it fits your printer's bed.")
    var length = 248.0

    @Parameter("Height", in: 26...60, step: 1, unit: "mm", description: "To the top of the plate. The eggs hang through the holes, so they need at least 26.")
    var height = 26.0

    await Model("holder") {
        Metadata(title: "Egg holder", description: "Print it as it is in the file, upside down, plate on the bed. No supports needed.")
        EggHolder(width: width, length: length, height: height).printable
    }
}
