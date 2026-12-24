#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Document {

        public enum Mode: Equatable, Sendable {
            case standard
            case limited
            case quirks
        }
    }
#endif
