import Foundation
import UIKit

public extension UIImage {
    /// - Parameter displayScale: scale to rasterize at, normally the display scale of the view
    ///   this image will be shown in. 0 (the default) means "this device's natural scale", which
    ///   is what `UIGraphicsBeginImageContextWithOptions` already does for an unspecified scale.
    static func roundedRectImage(with color: UIColor, cornerRadius: CGFloat, width: CGFloat? = nil, height: CGFloat? = nil, displayScale: CGFloat = 0) -> UIImage? {
        let minDimension = 2 * cornerRadius + 1
        let rect = CGRect(x: 0, y: 0, width: width ?? minDimension, height: height ?? minDimension)
        UIGraphicsBeginImageContextWithOptions(rect.size, false, displayScale)
        guard let context = UIGraphicsGetCurrentContext() else {
            return nil
        }
        context.setFillColor(color.cgColor)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
        path.fill()
        let capInsets = UIEdgeInsets(top: cornerRadius, left: cornerRadius, bottom: cornerRadius, right: cornerRadius)
        let image = UIGraphicsGetImageFromCurrentImageContext()?.resizableImage(withCapInsets: capInsets)
        UIGraphicsEndImageContext()
        return image
    }
}
