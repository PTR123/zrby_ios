import Foundation

extension String {
    var isValidEmail: Bool {
        let regex = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/
        return wholeMatch(of: regex) != nil
    }

    var isValidUsername: Bool {
        let regex = /^[\w一-鿿]{3,20}$/
        return wholeMatch(of: regex) != nil
    }

    var isValidPassword: Bool {
        count >= 6
    }
}
