#if Forest || Selectors
    import W3C_XML
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Instruction: Sendable {

            public let target: String
            public internal(set) var data: String

            public init(_ target: String, _ data: String = "") throws(WHATWG.DOM.Error) {
                guard Self.matches(target, first: W3C.XML.isNameStartChar, rest: W3C.XML.isNameChar), !data.holds("?>") else { throw .invalidCharacter }
                self.target = target
                self.data = data
            }
        }
    }

    extension WHATWG.DOM.Instruction: Hashable {

        public static func == (left: Self, right: Self) -> Bool {
            left.target.isIdentical(to: right.target) && left.data.isIdentical(to: right.data)
        }
    }

    extension WHATWG.DOM.Instruction {

        private static func matches(
            _ name: String,
            first: (Unicode.Scalar) -> Bool,
            rest: (Unicode.Scalar) -> Bool
        ) -> Bool {
            guard let start = name.unicodeScalars.first, first(start) else { return false }
            return name.unicodeScalars.dropFirst().allSatisfy(rest)
        }
    }
#endif
