#if Selectors
    public import W3C_CSS
    public import W3C_CSS_Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Selectors {

        public enum Error: Swift.Error, Equatable, Sendable {
            case syntax(W3C.CSS.Selector.Error)
            case undeclared(prefix: String)
            case unsupported(pseudoClass: String)
        }
    }
#endif
