#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        public mutating func insert(
            _ node: WHATWG.DOM.Node,
            before child: WHATWG.DOM.Node?,
            in parent: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) {
            try validate(node, before: child, in: parent, replacing: nil)
            place(node, before: child == node ? next(after: node) : child, in: parent)
        }

        public mutating func append(
            _ node: WHATWG.DOM.Node,
            to parent: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) {
            try insert(node, before: nil, in: parent)
        }

        public mutating func replace(
            _ child: WHATWG.DOM.Node,
            with node: WHATWG.DOM.Node,
            in parent: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) {
            try validate(node, before: child, in: parent, replacing: child)
            let following = next(after: child)
            let reference = following == node ? next(after: node) : following
            detach(node)
            move(node, into: document(of: parent))
            detach(child)
            place(node, before: reference, in: parent)
        }

        public mutating func remove(
            _ child: WHATWG.DOM.Node,
            from parent: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) {
            guard self.parent(of: child) == parent else { throw .notFound }
            detach(child)
        }

        public mutating func remove(_ node: WHATWG.DOM.Node) {
            detach(node)
        }

        public mutating func adopt(
            _ node: WHATWG.DOM.Node,
            into document: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) {
            guard !self[node].isDocument else { throw .notSupported }
            detach(node)
            move(node, into: self.document(of: document))
        }
    }

    extension WHATWG.DOM.Forest {

        private mutating func place(
            _ node: WHATWG.DOM.Node,
            before child: WHATWG.DOM.Node?,
            in parent: WHATWG.DOM.Node
        ) {
            let document = document(of: parent)
            guard self[node].isFragment else {
                detach(node)
                move(node, into: document)
                link(node, before: child, in: parent)
                return
            }
            while let first = first(in: node) {
                detach(first)
                move(first, into: document)
                link(first, before: child, in: parent)
            }
        }

        private mutating func move(_ node: WHATWG.DOM.Node, into document: WHATWG.DOM.Node) {
            guard self.document(of: node) != document else { return }
            var current: WHATWG.DOM.Node? = node
            while let moved = current {
                self[slot: moved].document = document
                current = step(after: moved, within: node)
            }
        }

        mutating func link(
            _ node: WHATWG.DOM.Node,
            before child: WHATWG.DOM.Node?,
            in parent: WHATWG.DOM.Node
        ) {
            let previous =
                if let child { self.previous(before: child) } else { last(in: parent) }
            self[slot: node].parent = parent
            self[slot: node].previous = previous
            self[slot: node].next = child
            if let previous {
                self[slot: previous].next = node
            } else {
                self[slot: parent].first = node
            }
            if let child {
                self[slot: child].previous = node
            } else {
                self[slot: parent].last = node
            }
        }

        mutating func detach(_ node: WHATWG.DOM.Node) {
            guard let parent = parent(of: node) else { return }
            let previous = previous(before: node)
            let next = next(after: node)
            if let previous {
                self[slot: previous].next = next
            } else {
                self[slot: parent].first = next
            }
            if let next {
                self[slot: next].previous = previous
            } else {
                self[slot: parent].last = previous
            }
            self[slot: node].parent = nil
            self[slot: node].previous = nil
            self[slot: node].next = nil
        }
    }
#endif
