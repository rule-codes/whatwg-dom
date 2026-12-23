#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Forest+Validity Tests` {
        private struct Fixture {
            var forest = WHATWG.DOM.Forest()
            let document: WHATWG.DOM.Node

            init(_ kind: WHATWG.DOM.Document.Kind = .html) {
                document = forest.create(WHATWG.DOM.Document(kind))
            }

            mutating func element(_ local: String = "a", _ children: [WHATWG.DOM.Node] = []) throws -> WHATWG.DOM.Node {
                let element = try forest.create(element: local, in: document)
                for child in children { try forest.append(child, to: element) }
                return element
            }

            func children(_ node: WHATWG.DOM.Node) -> [WHATWG.DOM.Node] {
                let forward = Array(forest.children(of: node))
                var backward: [WHATWG.DOM.Node] = []
                var current = forest.last(in: node)
                while let node = current {
                    backward.append(node)
                    current = forest.previous(before: node)
                }
                #expect(forward == backward.reversed())
                #expect(forward.allSatisfy { forest.parent(of: $0) == node })
                return forward
            }
        }

        @Test func `a leaf takes no child`() throws {
            var made = Fixture(.xml)
            let leaves = [
                made.forest.create(text: "", in: made.document),
                try made.forest.create(section: "", in: made.document),
                made.forest.create(comment: "", in: made.document),
                made.forest.create(try WHATWG.DOM.Instruction("p"), in: made.document),
                made.forest.create(try WHATWG.DOM.Doctype("html"), in: made.document),
            ]
            let node = try made.element()
            for leaf in leaves {
                #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(node, to: leaf) }
                #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.insert(leaf, before: node, in: leaf) }
            }
        }

        @Test func `a node does not go inside itself`() throws {
            var made = Fixture()
            let x = try made.element("x")
            let a = try made.element("a", [try made.element("b", [x])])
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(a, to: a) }
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(a, to: x) }
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(x, to: x) }
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.insert(a, before: made.document, in: x) }
        }

        @Test func `the reference child is a child of the parent, and this is asked before the kind of the node`() throws {
            var made = Fixture()
            let a = try made.element("a")
            let b = try made.element("b")
            let c = try made.element("c")
            let doctype = made.forest.create(try WHATWG.DOM.Doctype("html"), in: made.document)
            #expect(throws: WHATWG.DOM.Error.notFound) { try made.forest.insert(b, before: c, in: a) }
            #expect(throws: WHATWG.DOM.Error.notFound) { try made.forest.replace(c, with: b, in: a) }
            #expect(throws: WHATWG.DOM.Error.notFound) { try made.forest.insert(doctype, before: c, in: a) }
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(doctype, to: a) }
        }

        @Test func `a document takes no text and no document`() throws {
            var made = Fixture()
            let other = made.forest.create(WHATWG.DOM.Document())
            let text = made.forest.create(text: " ", in: made.document)
            let section = try made.forest.create(section: "", in: other)
            for node in [text, section, other] {
                #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(node, to: made.document) }
            }
            let a = try made.element()
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(other, to: a) }
            #expect(made.children(made.document).isEmpty)
        }

        @Test func `a document takes one element, after its doctype`() throws {
            var made = Fixture()
            let document = made.document
            let before = made.forest.create(comment: "", in: document)
            let doctype = made.forest.create(try WHATWG.DOM.Doctype("html"), in: document)
            let after = made.forest.create(comment: "", in: document)
            for node in [before, doctype, after] { try made.forest.append(node, to: document) }
            let html = try made.element("html")
            let second = try made.element("html")
            let single = made.forest.create(fragmentIn: document)
            try made.forest.append(second, to: single)
            for node in [html, single] {
                #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.insert(node, before: before, in: document) }
                #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.insert(node, before: doctype, in: document) }
            }
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.replace(before, with: html, in: document) }
            try made.forest.insert(html, before: after, in: document)
            #expect(made.children(document) == [before, doctype, html, after])
            for node in [try made.element(), single] {
                #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(node, to: document) }
                #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.replace(after, with: node, in: document) }
            }
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.insert(html, before: doctype, in: document) }
            try made.forest.replace(html, with: single, in: document)
            #expect(made.children(document) == [before, doctype, second, after])
            #expect(made.forest.parent(of: html) == nil)
        }

        @Test func `an element may take the place of the doctype`() throws {
            var made = Fixture()
            let doctype = made.forest.create(try WHATWG.DOM.Doctype("html"), in: made.document)
            try made.forest.append(doctype, to: made.document)
            let html = try made.element("html")
            try made.forest.replace(doctype, with: html, in: made.document)
            #expect(made.children(made.document) == [html])
        }

        @Test func `a document takes one doctype, before its element`() throws {
            var made = Fixture()
            let document = made.document
            let html = try made.element("html")
            let comment = made.forest.create(comment: "", in: document)
            try made.forest.append(html, to: document)
            try made.forest.append(comment, to: document)
            let doctype = made.forest.create(try WHATWG.DOM.Doctype("html"), in: document)
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(doctype, to: document) }
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.insert(doctype, before: comment, in: document) }
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.replace(comment, with: doctype, in: document) }
            try made.forest.insert(doctype, before: html, in: document)
            #expect(made.children(document) == [doctype, html, comment])
            let second = made.forest.create(try WHATWG.DOM.Doctype("x"), in: document)
            #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.insert(second, before: doctype, in: document) }
            try made.forest.replace(doctype, with: second, in: document)
            #expect(made.children(document) == [second, html, comment])
        }

        @Test func `a fragment with text or two elements does not go in a document`() throws {
            var made = Fixture()
            let two = made.forest.create(fragmentIn: made.document)
            try made.forest.append(try made.element(), to: two)
            try made.forest.append(try made.element(), to: two)
            let text = made.forest.create(fragmentIn: made.document)
            try made.forest.append(made.forest.create(comment: "", in: made.document), to: text)
            try made.forest.append(made.forest.create(text: "", in: made.document), to: text)
            for fragment in [two, text] {
                #expect(throws: WHATWG.DOM.Error.hierarchyRequest) { try made.forest.append(fragment, to: made.document) }
                #expect(made.children(fragment).count == 2)
            }
            let comments = made.forest.create(fragmentIn: made.document)
            try made.forest.append(made.forest.create(comment: "", in: made.document), to: comments)
            try made.forest.append(comments, to: made.document)
            #expect(made.children(made.document).count == 1)
        }
    }
#endif
