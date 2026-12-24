#if Selectors
    import W3C_CSS
    import W3C_CSS_Selectors
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    extension WHATWG.DOM.Selectors.Matcher {

        func isRoot(_ node: WHATWG.DOM.Node) -> Bool {
            guard let parent = forest.parent(of: node), case .document = forest[parent] else { return false }
            return true
        }

        func isScope(_ node: WHATWG.DOM.Node) -> Bool {
            scope.map { $0 == node } ?? isRoot(node)
        }

        func matches(
            _ node: WHATWG.DOM.Node,
            _ element: WHATWG.DOM.Element,
            _ pseudo: W3C.CSS.Selector.Pseudo.Class
        ) -> Bool {
            switch (pseudo.name, pseudo.argument) {
            case ("root", _): isRoot(node)
            case ("scope", _): isScope(node)
            case ("empty", _): isEmpty(node)
            case ("first-child", _): previousElement(before: node) == nil
            case ("last-child", _): nextElement(after: node) == nil
            case ("only-child", _): previousElement(before: node) == nil && nextElement(after: node) == nil
            case ("first-of-type", _): position(of: node, fromEnd: false, where: isType(element)) == 1
            case ("last-of-type", _): position(of: node, fromEnd: true, where: isType(element)) == 1

            case ("only-of-type", _):
                position(of: node, fromEnd: false, where: isType(element)) == 1
                    && position(of: node, fromEnd: true, where: isType(element)) == 1

            case ("nth-child", .nth(let nth, of: let list)): matches(node, nth, fromEnd: false, of: list)
            case ("nth-last-child", .nth(let nth, of: let list)): matches(node, nth, fromEnd: true, of: list)

            case ("nth-of-type", .nth(let nth, of: _)):
                Self.matches(position(of: node, fromEnd: false, where: isType(element)), nth)

            case ("nth-last-of-type", .nth(let nth, of: _)):
                Self.matches(position(of: node, fromEnd: true, where: isType(element)), nth)

            case ("not", .selectors(let list)): !matches(node, list)
            case ("is", .selectors(let list)), ("where", .selectors(let list)): matches(node, list)
            case ("has", .relative(let relatives)): relatives.contains { has(node, $0) }
            case ("lang", .identifiers(let ranges)): isLanguage(node, in: ranges)
            case ("any-link", _), ("link", _): isLink(element)
            default: false
            }
        }

        private func isEmpty(_ node: WHATWG.DOM.Node) -> Bool {
            forest.children(of: node).allSatisfy { child in
                switch forest[child] {
                case .element: false
                case .text(let data), .section(let data): data.isEmpty
                case .document, .doctype, .fragment, .instruction, .comment: true
                }
            }
        }

        private func isLink(_ element: WHATWG.DOM.Element) -> Bool {
            guard element.name.namespace == .html,
                element.name.local.utf8.elementsEqual("a".utf8) || element.name.local.utf8.elementsEqual("area".utf8)
            else { return false }
            return value("href", of: element) != nil
        }

        private func isType(_ element: WHATWG.DOM.Element) -> (WHATWG.DOM.Node) -> Bool {
            { sibling in
                guard case .element(let other) = forest[sibling] else { return false }
                return other.name.namespace == element.name.namespace
                    && other.name.local.utf8.elementsEqual(element.name.local.utf8)
            }
        }

        private func position(
            of node: WHATWG.DOM.Node,
            fromEnd: Bool,
            where isCounted: (WHATWG.DOM.Node) -> Bool
        ) -> Int {
            var position = 1
            var current = fromEnd ? nextElement(after: node) : previousElement(before: node)
            while let sibling = current {
                if isCounted(sibling) { position += 1 }
                current = fromEnd ? nextElement(after: sibling) : previousElement(before: sibling)
            }
            return position
        }

        private func matches(
            _ node: WHATWG.DOM.Node,
            _ nth: W3C.CSS.Selector.Nth,
            fromEnd: Bool,
            of list: W3C.CSS.Selector.List?
        ) -> Bool {
            guard let list else {
                return Self.matches(position(of: node, fromEnd: fromEnd) { _ in true }, nth)
            }
            guard matches(node, list) else { return false }
            return Self.matches(position(of: node, fromEnd: fromEnd) { matches($0, list) }, nth)
        }

        private static func matches(_ position: Int, _ nth: W3C.CSS.Selector.Nth) -> Bool {
            let (distance, overflow) = position.subtractingReportingOverflow(nth.offset)
            guard !overflow else { return false }
            guard nth.step != 0 else { return distance == 0 }
            return distance.isMultiple(of: nth.step) && (distance == 0 || (distance > 0) == (nth.step > 0))
        }

        private func has(_ node: WHATWG.DOM.Node, _ relative: W3C.CSS.Selector.Relative) -> Bool {
            let selector = relative.selector
            let anchor = Anchor(node: node, combinator: relative.combinator ?? .descendant)
            func isSubject(_ candidate: WHATWG.DOM.Node) -> Bool {
                guard case .element = forest[candidate] else { return false }
                return match(selector, at: selector.tail.count, candidate, anchor: anchor) == .matched
            }
            switch anchor.combinator {
            case .descendant, .child:
                return forest.descendants(of: node).contains(where: isSubject)

            case .next, .subsequent:
                return sequence(first: node, next: nextElement(after:)).dropFirst().contains { sibling in
                    isSubject(sibling) || forest.descendants(of: sibling).contains(where: isSubject)
                }

            case .column:
                return false
            }
        }
    }
#endif
