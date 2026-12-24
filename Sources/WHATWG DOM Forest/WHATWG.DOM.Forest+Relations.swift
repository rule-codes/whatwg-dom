#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        public func parent(of node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? { self[slot: node].parent }

        public func first(in node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? { self[slot: node].first }

        public func last(in node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? { self[slot: node].last }

        public func previous(before node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? { self[slot: node].previous }

        public func next(after node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? { self[slot: node].next }

        public func document(of node: WHATWG.DOM.Node) -> WHATWG.DOM.Node { self[slot: node].document }

        public func owner(of node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? {
            let document = document(of: node)
            return document == node ? nil : document
        }

        public func root(of node: WHATWG.DOM.Node) -> WHATWG.DOM.Node {
            var root = node
            while let parent = parent(of: root) { root = parent }
            return root
        }

        public func children(of node: WHATWG.DOM.Node) -> Walk {
            Walk(self, .siblings, from: first(in: node))
        }

        public func descendants(of node: WHATWG.DOM.Node) -> Walk {
            Walk(self, .subtree(node), from: first(in: node))
        }

        public func ancestors(of node: WHATWG.DOM.Node) -> Walk {
            Walk(self, .ancestors, from: parent(of: node))
        }

        public func following(_ node: WHATWG.DOM.Node) -> Walk {
            Walk(self, .following, from: step(after: node, within: nil))
        }

        public func preceding(_ node: WHATWG.DOM.Node) -> Walk {
            Walk(self, .preceding, from: step(before: node))
        }
    }

    extension WHATWG.DOM.Forest {

        func step(after node: WHATWG.DOM.Node, within root: WHATWG.DOM.Node?) -> WHATWG.DOM.Node? {
            first(in: node) ?? skip(node, within: root)
        }

        func skip(_ node: WHATWG.DOM.Node, within root: WHATWG.DOM.Node?) -> WHATWG.DOM.Node? {
            var node = node
            while node != root {
                if let next = next(after: node) { return next }
                guard let parent = parent(of: node) else { return nil }
                node = parent
            }
            return nil
        }

        func step(before node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? {
            guard var node = previous(before: node) else { return parent(of: node) }
            while let last = last(in: node) { node = last }
            return node
        }

        func properties(of node: WHATWG.DOM.Node) -> WHATWG.DOM.Document {
            guard case .document(let document) = self[document(of: node)] else { return WHATWG.DOM.Document() }
            return document
        }
    }
#endif
