#if Forest || Selectors
    import ASCII
    public import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        public func element(id: String, in root: WHATWG.DOM.Node) -> WHATWG.DOM.Node? {
            descendants(of: root).first { self.id(of: $0)?.isIdentical(to: id) ?? false }
        }

        public func elements(tagged qualified: String, in root: WHATWG.DOM.Node) -> [WHATWG.DOM.Node] {
            let isAny = qualified == "*"
            let isHTML = properties(of: root).kind == .html
            let lowered = ASCII.convert(qualified, to: .lower)
            return elements(in: root) { element in
                isAny
                    || element.name.matches(
                        qualified: isHTML && element.name.namespace == .html ? lowered : qualified
                    )
            }
        }

        public func elements(
            named local: String,
            in namespace: WHATWG.DOM.Namespace?,
            under root: WHATWG.DOM.Node
        ) -> [WHATWG.DOM.Node] {
            let isAnyName = local == "*"
            let isAnyNamespace = namespace?.isWildcard ?? false
            return elements(in: root) { element in
                (isAnyNamespace || element.name.namespace == namespace)
                    && (isAnyName || element.name.local.isIdentical(to: local))
            }
        }

        public func elements(classes: WHATWG.DOM.Tokens, in root: WHATWG.DOM.Node) -> [WHATWG.DOM.Node] {
            guard !classes.elements.isEmpty else { return [] }
            let isQuirks = properties(of: root).mode == .quirks
            func folded(_ text: String) -> WHATWG.DOM.Tokens {
                WHATWG.DOM.Tokens(isQuirks ? ASCII.convert(text, to: .lower) : text)
            }
            let wanted = folded(classes.description).elements
            return elements(in: root) { element in
                guard let value = element.attributes.first(where: { $0.name.matches("class", nil) })?.value
                else { return false }
                return wanted.allSatisfy(folded(value).contains)
            }
        }

        private func elements(
            in root: WHATWG.DOM.Node,
            where matches: (WHATWG.DOM.Element) -> Bool
        ) -> [WHATWG.DOM.Node] {
            descendants(of: root).filter { node in
                guard case .element(let element) = self[node] else { return false }
                return matches(element)
            }
        }
    }
#endif
