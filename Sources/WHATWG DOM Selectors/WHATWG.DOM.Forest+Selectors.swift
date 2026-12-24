#if Selectors
    public import WHATWG_DOM
    public import WHATWG_DOM_Forest

    extension WHATWG.DOM.Forest {

        public func matches(_ node: WHATWG.DOM.Node, _ selectors: WHATWG.DOM.Selectors) -> Bool {
            WHATWG.DOM.Selectors.Matcher(self, scope: node).matches(node, selectors.list)
        }

        public func element(
            matching selectors: WHATWG.DOM.Selectors,
            in root: WHATWG.DOM.Node
        ) -> WHATWG.DOM.Node? {
            let matcher = WHATWG.DOM.Selectors.Matcher(self, scope: root)
            return descendants(of: root).first { matcher.matches($0, selectors.list) }
        }

        public func elements(
            matching selectors: WHATWG.DOM.Selectors,
            in root: WHATWG.DOM.Node
        ) -> [WHATWG.DOM.Node] {
            let matcher = WHATWG.DOM.Selectors.Matcher(self, scope: root)
            return descendants(of: root).filter { matcher.matches($0, selectors.list) }
        }

        public func closest(
            matching selectors: WHATWG.DOM.Selectors,
            from node: WHATWG.DOM.Node
        ) -> WHATWG.DOM.Node? {
            let matcher = WHATWG.DOM.Selectors.Matcher(self, scope: node)
            var current: WHATWG.DOM.Node? = node
            while let candidate = current {
                if matcher.matches(candidate, selectors.list) { return candidate }
                current = parent(of: candidate)
            }
            return nil
        }
    }
#endif
