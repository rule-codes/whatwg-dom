#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        public mutating func clone(
            _ node: WHATWG.DOM.Node,
            subtree: WHATWG.DOM.Subtree = .excluded
        ) -> WHATWG.DOM.Node {
            copy(node, of: nil, subtree: subtree, into: owner(of: node))
        }

        public mutating func clone(
            _ node: WHATWG.DOM.Node,
            subtree: WHATWG.DOM.Subtree = .excluded,
            into document: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) -> WHATWG.DOM.Node {
            guard !self[node].isDocument else { throw .notSupported }
            return copy(node, of: nil, subtree: subtree, into: self.document(of: document))
        }

        public mutating func clone(
            _ node: WHATWG.DOM.Node,
            of forest: Self,
            subtree: WHATWG.DOM.Subtree = .excluded,
            into document: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) -> WHATWG.DOM.Node {
            guard !forest[node].isDocument else { throw .notSupported }
            return copy(node, of: forest, subtree: subtree, into: self.document(of: document))
        }

        private mutating func copy(
            _ node: WHATWG.DOM.Node,
            of forest: Self?,
            subtree: WHATWG.DOM.Subtree,
            into document: WHATWG.DOM.Node?
        ) -> WHATWG.DOM.Node {
            let source = forest?[slot: node] ?? self[slot: node]
            let root = add(source.content, in: document)
            guard subtree == .included else { return root }
            var original = node
            var copy = root
            var pending = source.first
            while true {
                if let child = pending {
                    let source = forest?[slot: child] ?? self[slot: child]
                    let added = add(source.content, in: document ?? root)
                    link(added, before: nil, in: copy)
                    original = child
                    copy = added
                    pending = source.first
                } else {
                    let source = forest?[slot: original] ?? self[slot: original]
                    guard original != node, let above = source.parent, let parent = parent(of: copy) else {
                        return root
                    }
                    original = above
                    copy = parent
                    pending = source.next
                }
            }
        }
    }
#endif
