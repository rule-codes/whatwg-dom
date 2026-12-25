#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Element: Sendable {

            public let name: Name
            public internal(set) var attributes: [Attribute]

            init(_ name: Name, _ attributes: [Attribute]) {
                self.name = name
                self.attributes = attributes
            }
        }
    }

    extension WHATWG.DOM.Element: Hashable {}
#endif
