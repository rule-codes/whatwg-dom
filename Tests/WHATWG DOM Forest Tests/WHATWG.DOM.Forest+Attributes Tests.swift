#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Forest+Attributes Tests` {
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

        @Test func `attributes keep the order in which they came`() throws {
            var made = Fixture()
            let a = try made.element()
            try made.forest.set("b", to: "1", of: a)
            try made.forest.set("a", to: "2", of: a)
            try made.forest.set("b", to: "3", of: a)
            #expect(made.forest.attributes(of: a).map(\.name.local) == ["b", "a"])
            #expect(made.forest.attributes(of: a).map(\.value) == ["3", "2"])
            made.forest.remove(attribute: "b", of: a)
            made.forest.remove(attribute: "none", of: a)
            #expect(made.forest.attributes(of: a).map(\.name.local) == ["a"])
            #expect(made.forest.attribute("b", of: a) == nil)
        }

        @Test func `a name is lowercased for an HTML element of an HTML document only`() throws {
            var made = Fixture()
            let html = try made.element()
            let svg = made.forest.create(WHATWG.DOM.Name(local: "svg", namespace: .svg), in: made.document)
            for node in [html, svg] { try made.forest.set("viewBox", to: "0", of: node) }
            #expect(made.forest.attributes(of: html).map(\.name.local) == ["viewbox"])
            #expect(made.forest.attributes(of: svg).map(\.name.local) == ["viewBox"])
            #expect(made.forest.attribute("VIEWBOX", of: html) == "0")
            #expect(made.forest.attribute("viewbox", of: svg) == nil)
            made.forest.remove(attribute: "ViewBox", of: html)
            #expect(made.forest.attributes(of: html).isEmpty)
        }

        @Test func `a namespace tells two attributes of one local name apart`() throws {
            var made = Fixture()
            let a = try made.element()
            try made.forest.set(WHATWG.DOM.Attribute(try .init(attribute: "x:href", namespace: .xlink), "1"), of: a)
            try made.forest.set("href", to: "2", of: a)
            #expect(made.forest.attribute("href", in: .xlink, of: a) == "1")
            #expect(made.forest.attribute("href", in: nil, of: a) == "2")
            #expect(made.forest.attribute("x:href", of: a) == "1")
            try made.forest.set(WHATWG.DOM.Attribute(try .init(attribute: "y:href", namespace: .xlink), "3"), of: a)
            #expect(made.forest.attribute("x:href", of: a) == "3")
            made.forest.remove(attribute: "href", in: .xlink, of: a)
            #expect(made.forest.attributes(of: a).map(\.value) == ["2"])
        }

        @Test func `a bad name and a node without attributes are refused`() throws {
            var made = Fixture()
            let a = try made.element()
            let text = made.forest.create(text: "", in: made.document)
            for name in ["", "a b", "a=", "a>", "a/"] {
                #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try made.forest.set(name, to: "", of: a) }
            }
            #expect(throws: WHATWG.DOM.Error.notSupported) { try made.forest.set("a", to: "", of: text) }
            #expect(throws: WHATWG.DOM.Error.notSupported) { try made.forest.set(WHATWG.DOM.Tokens("a"), of: text) }
            #expect(made.forest.attributes(of: text).isEmpty)
            made.forest.remove(attribute: "a", of: text)
        }

        @Test func `the id is the id attribute unless it is empty`() throws {
            var made = Fixture()
            let a = try made.element()
            #expect(made.forest.id(of: a) == nil)
            try made.forest.set("id", to: "", of: a)
            #expect(made.forest.id(of: a) == nil)
            try made.forest.set("id", to: " x ", of: a)
            #expect(made.forest.id(of: a) == " x ")
        }

        @Test func `the class list reads and writes the class attribute`() throws {
            var made = Fixture()
            let a = try made.element()
            try made.forest.set(WHATWG.DOM.Tokens(), of: a)
            #expect(made.forest.attribute("class", of: a) == nil)
            try made.forest.set("class", to: " b  a b", of: a)
            var classes = made.forest.classes(of: a)
            #expect(classes.elements == ["b", "a"])
            try classes.insert("c")
            try made.forest.set(classes, of: a)
            #expect(made.forest.attribute("class", of: a) == "b a c")
            try made.forest.set(WHATWG.DOM.Tokens(), of: a)
            #expect(made.forest.attribute("class", of: a)?.isEmpty == true)
        }
    }
#endif
