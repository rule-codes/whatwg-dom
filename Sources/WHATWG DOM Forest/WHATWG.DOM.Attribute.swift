#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Attribute: Sendable {

            public let name: Name
            public internal(set) var value: String

            public init(_ name: Name, _ value: String) {
                self.name = name
                self.value = value
            }
        }
    }

    extension WHATWG.DOM.Attribute: Equatable {

        public static func == (left: Self, right: Self) -> Bool {
            left.name == right.name && left.value.isIdentical(to: right.value)
        }
    }
#endif
