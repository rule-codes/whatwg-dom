#if Forest
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public enum Subtree: Equatable, Sendable {
            case included
            case excluded
        }
    }
#endif
