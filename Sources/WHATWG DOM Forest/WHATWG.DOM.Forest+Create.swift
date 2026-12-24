#if Forest || Selectors
    import ASCII
    public import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        public mutating func create(_ document: WHATWG.DOM.Document) -> WHATWG.DOM.Node {
            add(.document(document), in: nil)
        }

        public mutating func create(_ doctype: WHATWG.DOM.Doctype, in document: WHATWG.DOM.Node) -> WHATWG.DOM.Node {
            add(.doctype(doctype), in: self.document(of: document))
        }

        public mutating func create(fragmentIn document: WHATWG.DOM.Node) -> WHATWG.DOM.Node {
            add(.fragment, in: self.document(of: document))
        }

        public mutating func create(
            _ name: WHATWG.DOM.Name,
            _ attributes: [WHATWG.DOM.Attribute] = [],
            in document: WHATWG.DOM.Node
        ) -> WHATWG.DOM.Node {
            add(.element(WHATWG.DOM.Element(name, attributes)), in: self.document(of: document))
        }

        public mutating func create(
            element local: String,
            in document: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) -> WHATWG.DOM.Node {
            guard WHATWG.DOM.Name.isElement(local) else { throw .invalidCharacter }
            let kind = properties(of: document).kind
            return create(
                WHATWG.DOM.Name(
                    local: kind == .html ? ASCII.convert(local, to: .lower) : local,
                    namespace: kind == .xml ? nil : .html
                ),
                in: document
            )
        }

        public mutating func create(text: String, in document: WHATWG.DOM.Node) -> WHATWG.DOM.Node {
            add(.text(text), in: self.document(of: document))
        }

        public mutating func create(
            section data: String,
            in document: WHATWG.DOM.Node
        ) throws(WHATWG.DOM.Error) -> WHATWG.DOM.Node {
            guard properties(of: document).kind != .html else { throw .notSupported }
            guard !data.holds("]]>") else { throw .invalidCharacter }
            return add(.section(data), in: self.document(of: document))
        }

        public mutating func create(comment: String, in document: WHATWG.DOM.Node) -> WHATWG.DOM.Node {
            add(.comment(comment), in: self.document(of: document))
        }

        public mutating func create(
            _ instruction: WHATWG.DOM.Instruction,
            in document: WHATWG.DOM.Node
        ) -> WHATWG.DOM.Node {
            add(.instruction(instruction), in: self.document(of: document))
        }
    }
#endif
