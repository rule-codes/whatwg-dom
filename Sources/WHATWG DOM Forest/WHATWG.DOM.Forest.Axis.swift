#if Forest || Selectors
    import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        enum Axis {
            case siblings
            case subtree(WHATWG.DOM.Node)
            case ancestors
            case following
            case preceding
        }
    }
#endif
