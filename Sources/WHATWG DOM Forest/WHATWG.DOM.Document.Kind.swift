#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Document {

        public enum Kind: Equatable, Sendable {
            case html
            case xhtml
            case xml
        }
    }
#endif
