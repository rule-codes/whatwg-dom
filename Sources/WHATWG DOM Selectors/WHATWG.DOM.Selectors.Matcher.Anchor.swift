#if Selectors
    import W3C_CSS
    import W3C_CSS_Selectors
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    extension WHATWG.DOM.Selectors.Matcher {

        struct Anchor {
            let node: WHATWG.DOM.Node
            let combinator: W3C.CSS.Selector.Combinator
        }
    }

    extension WHATWG.DOM.Selectors.Matcher.Anchor {

        func relates(to element: WHATWG.DOM.Node, in matcher: WHATWG.DOM.Selectors.Matcher) -> Bool {
            switch combinator {
            case .descendant: matcher.forest.ancestors(of: element).contains(node)
            case .child: matcher.forest.parent(of: element) == node
            case .next: matcher.previousElement(before: element) == node

            case .subsequent:
                matcher.forest.parent(of: element) == matcher.forest.parent(of: node)
                    && sequence(first: element, next: matcher.previousElement(before:)).dropFirst().contains(node)

            case .column: false
            }
        }
    }
#endif
