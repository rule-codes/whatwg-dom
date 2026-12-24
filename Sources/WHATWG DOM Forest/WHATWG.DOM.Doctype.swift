#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Doctype: Sendable {

            public let name: String
            public let publicID: String
            public let systemID: String

            public init(_ name: String, publicID: String = "", systemID: String = "") throws(WHATWG.DOM.Error) {
                guard name.excludes(">") else { throw .invalidCharacter }
                self.name = name
                self.publicID = publicID
                self.systemID = systemID
            }
        }
    }
#endif
