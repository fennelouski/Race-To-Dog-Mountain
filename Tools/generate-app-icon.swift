// Package the approved Jungle Jewel artwork for every Apple target.
// Run `swift Tools/generate-app-icon.swift` from the repository root.
// Image-generation originals and prompts live in Release/Brand/JungleJewel.
import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

let brand = "Release/Brand/JungleJewel"
let tv = "TV/TVAssets.xcassets/TVIcon.brandassets"
let vision = "Vision/VisionAssets.xcassets/VisionIcon.solidimagestack"
let fm = FileManager.default
func load(_ path: String) -> CGImage {
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fatalError("Missing artwork: \(path)") }
    return image
}
let approved = load("\(brand)/approved-icon.png")
let backdrop = load("\(brand)/back.png")
let emblem = load("\(brand)/mark.png")
let leaves = load("\(brand)/leaf.png")
let shelf = load("\(brand)/top-shelf-master.png")
let space = CGColorSpace(name: CGColorSpace.sRGB)!
func canvas(_ w: Int, _ h: Int, opaque: Bool = false) -> CGContext {
    let info = opaque ? CGImageAlphaInfo.noneSkipLast : CGImageAlphaInfo.premultipliedLast
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                      space: space, bitmapInfo: info.rawValue)!
    c.interpolationQuality = .high
    return c
}
func write(_ c: CGContext, _ path: String) {
    let jpg = path.hasSuffix(".jpg")
    let type = jpg ? UTType.jpeg.identifier : UTType.png.identifier
    let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, type as CFString, 1, nil)!
    let props: [CFString: Any] = jpg ? [kCGImageDestinationLossyCompressionQuality: 0.96] : [:]
    CGImageDestinationAddImage(dest, c.makeImage()!, props as CFDictionary)
    precondition(CGImageDestinationFinalize(dest), "Cannot save \(path)")
}
func contain(_ image: CGImage, in rect: CGRect, on c: CGContext) {
    let ratio = min(rect.width / CGFloat(image.width), rect.height / CGFloat(image.height))
    let w = CGFloat(image.width) * ratio, h = CGFloat(image.height) * ratio
    c.draw(image, in: CGRect(x: rect.midX - w / 2, y: rect.midY - h / 2, width: w, height: h))
}
func cover(_ image: CGImage, in rect: CGRect, on c: CGContext) {
    c.saveGState(); c.clip(to: rect)
    let ratio = max(rect.width / CGFloat(image.width), rect.height / CGFloat(image.height))
    let w = CGFloat(image.width) * ratio, h = CGFloat(image.height) * ratio
    c.draw(image, in: CGRect(x: rect.midX - w / 2, y: rect.midY - h / 2, width: w, height: h))
    c.restoreGState()
}
func layer(_ name: String, w: Int, h: Int, vision: Bool = false) -> CGContext {
    let c = canvas(w, h, opaque: name == "Back")
    let rect = CGRect(x: 0, y: 0, width: w, height: h)
    if name == "Back" { cover(backdrop, in: rect, on: c) }
    if name == "Middle" {
        // Center the emblem with clearance for TV focus motion and Vision's circular mask.
        let side = CGFloat(vision ? w : h) * (vision ? 0.80 : 0.94)
        contain(emblem, in: CGRect(x: rect.midX - side / 2, y: rect.midY - side / 2, width: side, height: side), on: c)
    }
    if name == "Front" {
        // Independent transparent leaf clusters create a third, visibly different depth plane.
        let inset = vision ? CGFloat(w) * 0.06 : CGFloat(h) * 0.07
        c.draw(leaves, in: rect.insetBy(dx: inset, dy: inset))
    }
    return c
}
let squareRoots = ["Tally Tangle/Images.xcassets/AppIcon.appiconset", "Tally Tangle/Icons/iphone",
                   "Messages/Assets.xcassets/AppIcon.appiconset", "Watch/WatchAssets.xcassets/WatchIcon.appiconset"]
var exports = 0
for root in squareRoots {
    for file in try fm.contentsOfDirectory(atPath: root) where file.hasSuffix(".png") || file.hasPrefix("iTunesArtwork") {
        let path = "\(root)/\(file)", old = load(path)
        guard old.width == old.height else { continue }
        let c = canvas(old.width, old.height, opaque: true)
        let rect = CGRect(x: 0, y: 0, width: old.width, height: old.height)
        if root.hasPrefix("Watch/") {
            cover(backdrop, in: rect, on: c)
            contain(emblem, in: rect.insetBy(dx: rect.width * 0.10, dy: rect.height * 0.10), on: c)
        } else { c.draw(approved, in: rect) }
        write(c, path); exports += 1
    }
}
let legacy = canvas(1024, 1024, opaque: true)
legacy.draw(approved, in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
write(legacy, "Tally Tangle/Icons/Tally Tangle Full Size Icon.png")
for name in ["Back", "Middle", "Front"] {
    write(layer(name, w: 1024, h: 1024, vision: true), "\(vision)/\(name).solidimagestacklayer/Content.imageset/\(name).png")
}
for (stack, w, h) in [("AppIcon.imagestack", 400, 240), ("AppIcon-AppStore.imagestack", 1280, 768)] {
    for scale in [1, 2] {
        let suffix = scale == 1 ? "" : "@2x"
        let layers = ["Back", "Middle", "Front"].map { name -> CGContext in
            let c = layer(name, w: w * scale, h: h * scale)
            write(c, "\(tv)/\(stack)/\(name).imagestacklayer/Content.imageset/image\(suffix).png")
            return c
        }
        if scale == 2 {
            let c = canvas(w * scale, h * scale, opaque: true)
            for l in layers { c.draw(l.makeImage()!, in: CGRect(x: 0, y: 0, width: w * scale, height: h * scale)) }
            write(c, "\(brand)/\(stack == "AppIcon.imagestack" ? "tv-icon-preview" : "tv-store-icon-preview").png")
        }
    }
}
for (name, w) in [("TopShelf", 1920), ("TopShelfWide", 2320)] {
    for scale in [1, 2] {
        let c = canvas(w * scale, 720 * scale, opaque: true)
        cover(shelf, in: CGRect(x: 0, y: 0, width: w * scale, height: 720 * scale), on: c)
        write(c, "\(tv)/\(name).imageset/image@\(scale)x.png")
    }
}
// Dynamic shelves retain actual shipped gameplay, framed by the new identity.
for i in 1...3 {
    let c = canvas(1920, 1080, opaque: true)
    cover(backdrop, in: CGRect(x: 0, y: 0, width: 1920, height: 1080), on: c)
    contain(emblem, in: CGRect(x: 90, y: 390, width: 540, height: 540), on: c)
    let font = CTFontCreateWithName("AvenirNext-Bold" as CFString, 58, nil)
    let attrs: [NSAttributedString.Key: Any] = [.init(kCTFontAttributeName as String): font,
        .init(kCTForegroundColorAttributeName as String): CGColor(red: 0.90, green: 1, blue: 0.83, alpha: 1)]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: "Tally Tangle", attributes: attrs))
    c.textPosition = CGPoint(x: 140, y: 280); CTLineDraw(line, c)
    let card = CGRect(x: 730, y: 230, width: 1100, height: 618.75)
    c.setFillColor(CGColor(red: 0.30, green: 0.92, blue: 0.72, alpha: 0.35))
    c.addPath(CGPath(roundedRect: card.insetBy(dx: -3, dy: -3), cornerWidth: 32, cornerHeight: 32, transform: nil)); c.fillPath()
    c.saveGState()
    c.addPath(CGPath(roundedRect: card, cornerWidth: 30, cornerHeight: 30, transform: nil)); c.clip()
    contain(load("\(brand)/OriginalShelf/shelf-item-\(i).jpg"), in: card, on: c)
    c.restoreGState()
    write(c, "TVShelf/shelf-item-\(i).jpg")
}
print("Packaged \(exports) square icons, Vision depth stack, both TV depth stacks, four Top Shelf fallback sizes and three gameplay shelves.")
