#if Selectors
    public import W3C_CSS
    public import W3C_CSS_Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Selectors: Sendable {

            let list: W3C.CSS.Selector.List

            public init(_ list: W3C.CSS.Selector.List) throws(Error) {
                self.list = try Self.checked(list)
            }
        }
    }

    extension WHATWG.DOM.Selectors {

        public init(_ selector: W3C.CSS.Selector) throws(Error) {
            try self.init(W3C.CSS.Selector.List([selector]))
        }

        public init(parsing text: some StringProtocol) throws(Error) {
            let list: W3C.CSS.Selector.List
            do throws(W3C.CSS.Selector.Error) {
                list = try W3C.CSS.Selector.List(parsing: text)
            } catch {
                throw .syntax(error)
            }
            try self.init(list)
        }
    }

    extension WHATWG.DOM.Selectors: Hashable {}
#endif
