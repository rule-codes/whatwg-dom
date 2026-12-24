#if Forest || Selectors
    import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        func validate(
            _ node: WHATWG.DOM.Node,
            before child: WHATWG.DOM.Node?,
            in parent: WHATWG.DOM.Node,
            replacing replaced: WHATWG.DOM.Node?
        ) throws(WHATWG.DOM.Error) {
            switch self[parent] {
            case .document, .fragment, .element: break
            case .doctype, .text, .section, .instruction, .comment: throw .hierarchyRequest
            }
            guard !isAncestor(node, orSelfOf: parent) else { throw .hierarchyRequest }
            if let child, self.parent(of: child) != parent { throw .notFound }
            let content = self[node]
            guard !content.isDocument else { throw .hierarchyRequest }
            guard self[parent].isDocument else {
                guard !content.isDoctype else { throw .hierarchyRequest }
                return
            }
            let isAllowed =
                switch content {
                case .document, .text, .section: false
                case .comment, .instruction: true
                case .doctype: allowsDoctype(before: child, in: parent, replacing: replaced)
                case .element: allowsElement(before: child, in: parent, replacing: replaced)
                case .fragment: allows(fragment: node, before: child, in: parent, replacing: replaced)
                }
            guard isAllowed else { throw .hierarchyRequest }
        }

        private func isAncestor(_ node: WHATWG.DOM.Node, orSelfOf other: WHATWG.DOM.Node) -> Bool {
            node == other || (first(in: node) != nil && ancestors(of: other).contains(node))
        }

        private func allows(
            fragment: WHATWG.DOM.Node,
            before child: WHATWG.DOM.Node?,
            in document: WHATWG.DOM.Node,
            replacing replaced: WHATWG.DOM.Node?
        ) -> Bool {
            var elements = 0
            for part in children(of: fragment) {
                if self[part].isText { return false }
                if self[part].isElement { elements += 1 }
            }
            return elements == 0
                || (elements == 1 && allowsElement(before: child, in: document, replacing: replaced))
        }

        private func allowsElement(
            before child: WHATWG.DOM.Node?,
            in document: WHATWG.DOM.Node,
            replacing replaced: WHATWG.DOM.Node?
        ) -> Bool {
            let hasElement = children(of: document).contains { $0 != replaced && self[$0].isElement }
            guard !hasElement else { return false }
            guard let child else { return true }
            return (child == replaced || !self[child].isDoctype)
                && !Walk(self, .siblings, from: next(after: child)).contains { self[$0].isDoctype }
        }

        private func allowsDoctype(
            before child: WHATWG.DOM.Node?,
            in document: WHATWG.DOM.Node,
            replacing replaced: WHATWG.DOM.Node?
        ) -> Bool {
            let hasDoctype = children(of: document).contains { $0 != replaced && self[$0].isDoctype }
            return !hasDoctype
                && !children(of: document).prefix { $0 != child }.contains { self[$0].isElement }
        }
    }
#endif
