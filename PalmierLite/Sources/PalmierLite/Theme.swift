import SwiftUI

enum Theme {
    static let background = Color(red: 0.09, green: 0.09, blue: 0.10)
    static let surface    = Color(red: 0.13, green: 0.13, blue: 0.15)
    static let raised     = Color(red: 0.17, green: 0.17, blue: 0.20)
    static let border     = Color.white.opacity(0.08)
    static let accent     = Color(red: 0.30, green: 0.50, blue: 1.00)
    static let primary    = Color.white.opacity(0.90)
    static let secondary  = Color.white.opacity(0.55)
    static let muted      = Color.white.opacity(0.30)

    enum Sp {
        static let xxs: CGFloat = 2
        static let xs:  CGFloat = 4
        static let sm:  CGFloat = 8
        static let md:  CGFloat = 12
        static let lg:  CGFloat = 16
        static let xl:  CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum R {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 6
        static let md: CGFloat = 10
        static let lg: CGFloat = 14
    }
}
