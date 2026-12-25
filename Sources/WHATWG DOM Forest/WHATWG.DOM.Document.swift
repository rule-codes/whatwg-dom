#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Document: Sendable {

            public let kind: Kind
            public internal(set) var mode: Mode

            public init(_ kind: Kind = .xml, mode: Mode = .standard) {
                self.kind = kind
                self.mode = mode
            }
        }
    }

    extension WHATWG.DOM.Document: Hashable {}
#endif
