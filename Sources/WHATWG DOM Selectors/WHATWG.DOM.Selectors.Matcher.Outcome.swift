#if Selectors
    import WHATWG_DOM

    extension WHATWG.DOM.Selectors.Matcher {

        enum Outcome {
            case matched
            case failed
            case failedForSiblings
            case failedEverywhere
        }
    }
#endif
