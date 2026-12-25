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

    extension WHATWG.DOM.Doctype: Hashable {

        public static func == (left: Self, right: Self) -> Bool {
            left.name.isIdentical(to: right.name) && left.publicID.isIdentical(to: right.publicID)
                && left.systemID.isIdentical(to: right.systemID)
        }
    }
#endif
