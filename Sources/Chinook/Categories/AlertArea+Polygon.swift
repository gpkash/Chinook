//
//  AlertArea+Polygon.swift
//  Chinook
//
//  Created by Gary Kash on 2020-12-21.
//

#if canImport(CoreGraphics)
import CoreGraphics
#endif
#if canImport(CoreGraphics)
import Foundation

public extension AlertArea {
    /// The area's polygon as a closed path (x is longitude, y is latitude). Points that don't parse are skipped.
    var cgPath: CGPath {
        let path = CGMutablePath()
        var isFirstPoint = true

        for latLonString in polygon.components(separatedBy: " ") {
            let latLon = latLonString.components(separatedBy: ",")

            guard latLon.count == 2,
                  let latitude = Double(latLon[0]),
                  let longitude = Double(latLon[1]) else { continue }

            let point = CGPoint(latitude: latitude, longitude: longitude)

            if isFirstPoint {
                path.move(to: point)
                isFirstPoint = false
            }
            else {
                path.addLine(to: point)
            }
        }

        path.closeSubpath()

        return path
    }

    func inEffectFor(siteData: SiteData) -> Bool {
        guard let point = siteData.point else { return false }
        return cgPath.contains(point)
    }
}

#endif

#if !canImport(CoreGraphics)
import Foundation

public extension AlertArea {
    func inEffectFor(siteData: SiteData) -> Bool {
        guard let point = siteData.point else { return false }
        let vertices = polygon.components(separatedBy: " ").compactMap { pair -> CGPoint? in
            let latLon = pair.components(separatedBy: ",")
            guard latLon.count == 2, let latitude = Double(latLon[0]), let longitude = Double(latLon[1]) else { return nil }
            return CGPoint(latitude: latitude, longitude: longitude)
        }
        guard var previous = vertices.last else { return false }
        var inside = false
        for vertex in vertices {
            if (vertex.y > point.y) != (previous.y > point.y),
               point.x < (previous.x - vertex.x) * (point.y - vertex.y) / (previous.y - vertex.y) + vertex.x {
                inside.toggle()
            }
            previous = vertex
        }
        return inside
    }
}
#endif
