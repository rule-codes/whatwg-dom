#if Selectors
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest
    import WHATWG_DOM_Selectors

    struct Outline {
        enum Child {
            case element(Outline)
            case text(String)
            case comment(String)
        }

        let name: String
        let attributes: [(String, String)]
        let children: [Child]
    }

    func element(
        _ name: String,
        _ attributes: KeyValuePairs<String, String> = [:],
        _ children: Outline.Child...
    ) -> Outline.Child {
        .element(Outline(name: name, attributes: attributes.map { ($0.key, $0.value) }, children: children))
    }

    struct Fixture {
        var forest = WHATWG.DOM.Forest()
        let document: WHATWG.DOM.Node

        init(_ root: Outline.Child, _ kind: WHATWG.DOM.Document.Kind = .html) throws {
            document = forest.create(WHATWG.DOM.Document(kind))
            try add(root, to: document)
        }

        private mutating func add(_ child: Outline.Child, to parent: WHATWG.DOM.Node) throws {
            switch child {
            case .text(let data): try forest.append(forest.create(text: data, in: document), to: parent)
            case .comment(let data): try forest.append(forest.create(comment: data, in: document), to: parent)

            case .element(let outline):
                let node = try forest.create(element: outline.name, in: document)
                for (name, value) in outline.attributes { try forest.set(name, to: value, of: node) }
                try forest.append(node, to: parent)
                for child in outline.children { try add(child, to: node) }
            }
        }

        subscript(id: String) -> WHATWG.DOM.Node {
            get throws { try #require(forest.element(id: id, in: document)) }
        }

        func ids(_ nodes: [WHATWG.DOM.Node]) -> [String] {
            nodes.map { forest.id(of: $0) ?? "-" }
        }

        func found(_ selectors: String, in root: String? = nil) throws -> [String] {
            let start = try root.map { try self[$0] } ?? document
            return ids(forest.elements(matching: try WHATWG.DOM.Selectors(parsing: selectors), in: start))
        }
    }
#endif
