#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Namespace: Sendable {

            public let name: String

            public init?(_ name: String) {
                guard !name.isEmpty else { return nil }
                self.name = name
            }

            private init(known name: String) {
                self.name = name
            }
        }
    }

    extension WHATWG.DOM.Namespace {
        public static let html = Self(known: "http://www.w3.org/1999/xhtml")
        public static let mathml = Self(known: "http://www.w3.org/1998/Math/MathML")
        public static let svg = Self(known: "http://www.w3.org/2000/svg")
        public static let xlink = Self(known: "http://www.w3.org/1999/xlink")
        public static let xml = Self(known: "http://www.w3.org/XML/1998/namespace")
        public static let xmlns = Self(known: "http://www.w3.org/2000/xmlns/")

        var isWildcard: Bool { name == "*" }
    }

    extension WHATWG.DOM.Namespace: Hashable {

        public static func == (left: Self, right: Self) -> Bool {
            left.name.isIdentical(to: right.name)
        }

        public func hash(into hasher: inout Hasher) {
            for unit in name.utf8 { hasher.combine(unit) }
        }
    }
#endif
