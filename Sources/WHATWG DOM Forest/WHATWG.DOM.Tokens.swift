#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Tokens: Sendable {

            public private(set) var elements: [String]

            public init(_ text: String = "") {
                elements = []
                for part in text.utf8.split(whereSeparator: \.isDOMWhitespace) {
                    append(String(Substring(part)))
                }
            }
        }
    }

    extension WHATWG.DOM.Tokens {

        public func contains(_ token: String) -> Bool {
            position(of: token) != nil
        }

        public mutating func insert(_ token: String) throws(WHATWG.DOM.Error) {
            try Self.validate(token)
            append(token)
        }

        public mutating func remove(_ token: String) throws(WHATWG.DOM.Error) {
            try Self.validate(token)
            if let position = position(of: token) { elements.remove(at: position) }
        }

        @discardableResult
        public mutating func toggle(_ token: String) throws(WHATWG.DOM.Error) -> Bool {
            try Self.validate(token)
            guard let position = position(of: token) else {
                elements.append(token)
                return true
            }
            elements.remove(at: position)
            return false
        }

        @discardableResult
        public mutating func replace(_ token: String, with other: String) throws(WHATWG.DOM.Error) -> Bool {
            guard !token.isEmpty, !other.isEmpty else { throw .syntax }
            try Self.validate(token)
            try Self.validate(other)
            guard let old = position(of: token) else { return false }
            guard let new = position(of: other), new != old else {
                elements[old] = other
                return true
            }
            elements[min(old, new)] = other
            elements.remove(at: max(old, new))
            return true
        }

        private mutating func append(_ token: String) {
            if !contains(token) { elements.append(token) }
        }

        private func position(of token: String) -> Int? {
            elements.firstIndex { $0.isIdentical(to: token) }
        }

        private static func validate(_ token: String) throws(WHATWG.DOM.Error) {
            guard !token.isEmpty else { throw .syntax }
            guard !token.utf8.contains(where: \.isDOMWhitespace) else { throw .invalidCharacter }
        }
    }

    extension WHATWG.DOM.Tokens: Hashable {

        public static func == (left: Self, right: Self) -> Bool {
            left.elements.elementsEqual(right.elements) { $0.isIdentical(to: $1) }
        }
    }

    extension WHATWG.DOM.Tokens: CustomStringConvertible {
        public var description: String { elements.joined(separator: " ") }
    }
#endif
