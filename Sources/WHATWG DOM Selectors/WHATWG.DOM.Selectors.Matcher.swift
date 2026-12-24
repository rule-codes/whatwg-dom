#if Selectors
    import W3C_CSS
    import W3C_CSS_Selectors
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    extension WHATWG.DOM.Selectors {

        struct Matcher {

            let forest: WHATWG.DOM.Forest
            let scope: WHATWG.DOM.Node?

            init(_ forest: WHATWG.DOM.Forest, scope: WHATWG.DOM.Node) {
                self.forest = forest
                if case .element = forest[scope] { self.scope = scope } else { self.scope = nil }
            }
        }
    }

    extension WHATWG.DOM.Selectors.Matcher {

        func matches(_ node: WHATWG.DOM.Node, _ list: W3C.CSS.Selector.List) -> Bool {
            guard case .element = forest[node] else { return false }
            return list.selectors.contains { selector in
                match(selector, at: selector.tail.count, node, anchor: nil) == .matched
            }
        }

        func match(
            _ selector: W3C.CSS.Selector,
            at position: Int,
            _ element: WHATWG.DOM.Node,
            anchor: Anchor?
        ) -> Outcome {
            let compound = position == 0 ? selector.head : selector.tail[position - 1].compound
            guard matches(element, compound) else { return .failed }
            guard position > 0 else {
                guard let anchor else { return .matched }
                return anchor.relates(to: element, in: self) ? .matched : .failed
            }
            let combinator = selector.tail[position - 1].combinator
            let isSibling: Bool
            switch combinator {
            case .descendant, .child: isSibling = false
            case .next, .subsequent: isSibling = true
            case .column: return .failedEverywhere
            }
            var candidate = isSibling ? previousElement(before: element) : parentElement(of: element)
            while let current = candidate {
                let outcome = match(selector, at: position - 1, current, anchor: anchor)
                if outcome == .matched || outcome == .failedEverywhere { return outcome }
                switch combinator {
                case .next: return outcome
                case .child: return .failedForSiblings
                case .subsequent where outcome == .failedForSiblings: return outcome
                case .subsequent, .descendant, .column: break
                }
                candidate = isSibling ? previousElement(before: current) : parentElement(of: current)
            }
            return isSibling ? .failedForSiblings : .failedEverywhere
        }

        func matches(_ node: WHATWG.DOM.Node, _ compound: W3C.CSS.Selector.Compound) -> Bool {
            guard case .element(let element) = forest[node] else { return false }
            return compound.parts.allSatisfy { part in
                switch part {
                case .universal: true
                case .namespacedUniversal(let namespace): matches(element, namespace: namespace)
                case .nesting: isScope(node)
                case .type(let type): matches(node, element, type)
                case .class(let name): holds(element, class: name, in: node)
                case .id(let name): holds(element, id: name, in: node)
                case .attribute(let attribute): matches(node, element, attribute)
                case .pseudoClass(let pseudo): matches(node, element, pseudo)
                case .pseudoElement: false
                }
            }
        }

        func parentElement(of node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? {
            guard let parent = forest.parent(of: node), case .element = forest[parent] else { return nil }
            return parent
        }

        func previousElement(before node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? {
            var current = forest.previous(before: node)
            while let sibling = current {
                if case .element = forest[sibling] { return sibling }
                current = forest.previous(before: sibling)
            }
            return nil
        }

        func nextElement(after node: WHATWG.DOM.Node) -> WHATWG.DOM.Node? {
            var current = forest.next(after: node)
            while let sibling = current {
                if case .element = forest[sibling] { return sibling }
                current = forest.next(after: sibling)
            }
            return nil
        }
    }
#endif
