import SwiftUI

struct BrandLogoView: View {
    var size: CGFloat
    var cornerRadius: CGFloat

    var body: some View {
        Group {
            if UIImage(named: "BrandLogo") != nil {
                Image("BrandLogo")
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
            } else {
                Image("servipag-logo-1024")
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}
