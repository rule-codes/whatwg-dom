#if Forest || Selectors
    import ASCII
    public import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        public func attributes(of node: WHATWG.DOM.Node) -> [WHATWG.DOM.Attribute] {
            guard case .element(let element) = self[node] else { return [] }
            return element.attributes
        }

        public func attribute(_ qualified: String, of node: WHATWG.DOM.Node) -> String? {
            let qualified = folded(qualified, for: node)
            return attributes(of: node).first { $0.name.matches(qualified: qualified) }?.value
        }

        public func attribute(
            _ local: String,
            in namespace: WHATWG.DOM.Namespace?,
            of node: WHATWG.DOM.Node
        ) -> String? {
            attributes(of: node).first { $0.name.matches(local, namespace) }?.value
        }

        public mutating func set(
            _ qualified: String,
            to value: String,
            of node: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) {
            guard WHATWG.DOM.Name.isAttribute(qualified) else { throw .invalidCharacter }
            let qualified = folded(qualified, for: node)
            try set(WHATWG.DOM.Attribute(WHATWG.DOM.Name(local: qualified), value), of: node) {
                $0.matches(qualified: qualified)
            }
        }

        public mutating func set(
            _ attribute: WHATWG.DOM.Attribute,
            of node: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) {
            try set(attribute, of: node) { $0.matches(attribute.name.local, attribute.name.namespace) }
        }

        public mutating func remove(attribute qualified: String, of node: WHATWG.DOM.Node) {
            let qualified = folded(qualified, for: node)
            remove(from: node) { $0.matches(qualified: qualified) }
        }

        public mutating func remove(
            attribute local: String,
            in namespace: WHATWG.DOM.Namespace?,
            of node: WHATWG.DOM.Node
        ) {
            remove(from: node) { $0.matches(local, namespace) }
        }
    }

    extension WHATWG.DOM.Forest {

        public func id(of node: WHATWG.DOM.Node) -> String? {
            guard let id = attribute("id", in: nil, of: node), !id.isEmpty else { return nil }
            return id
        }

        public func classes(of node: WHATWG.DOM.Node) -> WHATWG.DOM.Tokens {
            WHATWG.DOM.Tokens(attribute("class", in: nil, of: node) ?? "")
        }

        public mutating func set(
            _ classes: WHATWG.DOM.Tokens,
            of node: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) {
            guard self[node].isElement else { throw .notSupported }
            guard !classes.elements.isEmpty || attribute("class", in: nil, of: node) != nil else { return }
            try set(WHATWG.DOM.Attribute(WHATWG.DOM.Name(local: "class"), classes.description), of: node)
        }
    }

    extension WHATWG.DOM.Forest {

        private func folded(_ qualified: String, for node: WHATWG.DOM.Node) -> String {
            guard case .element(let element) = self[node], element.name.namespace == .html,
                properties(of: node).kind == .html
            else { return qualified }
            return ASCII.convert(qualified, to: .lower)
        }

        private mutating func set(
            _ attribute: WHATWG.DOM.Attribute,
            of node: WHATWG.DOM.Node,
            where matches: (WHATWG.DOM.Name) -> Bool
        ) throws(WHATWG.DOM.Error) {
            guard case .element(var element) = self[node] else { throw .notSupported }
            if let index = element.attributes.firstIndex(where: { matches($0.name) }) {
                element.attributes[index].value = attribute.value
            } else {
                element.attributes.append(attribute)
            }
            self[slot: node].content = .element(element)
        }

        private mutating func remove(from node: WHATWG.DOM.Node, where matches: (WHATWG.DOM.Name) -> Bool) {
            guard case .element(var element) = self[node],
                let index = element.attributes.firstIndex(where: { matches($0.name) })
            else { return }
            element.attributes.remove(at: index)
            self[slot: node].content = .element(element)
        }
    }
#endif
