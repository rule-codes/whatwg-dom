#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public enum Error: Swift.Error, Equatable {
            case hierarchyRequest
            case invalidCharacter
            case namespace
            case notFound
            case notSupported
            case syntax
        }
    }
#endif
