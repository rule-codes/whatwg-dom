#if Forest
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Element: Sendable {

            public let name: Name
            public internal(set) var attributes: [Attribute]

            init(_ name: Name) {
                self.name = name
                self.attributes = []
            }
        }
    }
#endif
