#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Forest+Elements Tests` {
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

        @Test func `the first element in tree order has the id`() throws {
            var made = Fixture()
            let deep = try made.element("b")
            let late = try made.element("c")
            let a = try made.element("a", [try made.element("p", [deep]), late])
            for node in [a, late, deep] { try made.forest.set("id", to: "x", of: node) }
            #expect(made.forest.element(id: "x", in: a) == deep)
            #expect(made.forest.element(id: "X", in: a) == nil)
            #expect(made.forest.element(id: "x", in: made.document) == nil)
            try made.forest.set("id", to: "", of: deep)
            #expect(made.forest.element(id: "", in: a) == nil)
        }

        @Test func `a tag name is lowercased for HTML elements of an HTML document only`() throws {
            var made = Fixture()
            let html = try made.element("foo")
            let upper = made.forest.create(WHATWG.DOM.Name(local: "FOO", namespace: .html), in: made.document)
            let foreign = made.forest.create(WHATWG.DOM.Name(local: "FOO", namespace: .svg), in: made.document)
            let prefixed = made.forest.create(WHATWG.DOM.Name(local: "foo", prefix: "s", namespace: .svg), in: made.document)
            let a = try made.element("a", [html, upper, foreign, prefixed])
            #expect(made.forest.elements(tagged: "FOO", in: a) == [html, foreign])
            #expect(made.forest.elements(tagged: "foo", in: a) == [html])
            #expect(made.forest.elements(tagged: "s:foo", in: a) == [prefixed])
            #expect(made.forest.elements(tagged: "*", in: a) == [html, upper, foreign, prefixed])
            let xml = made.forest.create(WHATWG.DOM.Document())
            try made.forest.adopt(a, into: xml)
            #expect(made.forest.elements(tagged: "FOO", in: a) == [upper, foreign])
        }

        @Test func `a namespace and local name match exactly or by an asterisk`() throws {
            var made = Fixture()
            let html = try made.element("x")
            let svg = made.forest.create(WHATWG.DOM.Name(local: "x", prefix: "s", namespace: .svg), in: made.document)
            let none = made.forest.create(WHATWG.DOM.Name(local: "y"), in: made.document)
            let a = try made.element("a", [html, svg, none])
            let any = WHATWG.DOM.Namespace("*")
            #expect(made.forest.elements(named: "x", in: .svg, under: a) == [svg])
            #expect(made.forest.elements(named: "x", in: any, under: a) == [html, svg])
            #expect(made.forest.elements(named: "*", in: .html, under: a) == [html])
            #expect(made.forest.elements(named: "*", in: nil, under: a) == [none])
            #expect(made.forest.elements(named: "*", in: any, under: a) == [html, svg, none])
            #expect(made.forest.elements(named: "X", in: .html, under: a).isEmpty)
        }

        @Test func `an element matches when it has every class`() throws {
            var made = Fixture()
            let p = [try made.element("p"), try made.element("p"), try made.element("p")]
            for (node, value) in zip(p, ["aaa bbb", "aaa ccc", "bbb\u{0C}ccc"]) { try made.forest.set("class", to: value, of: node) }
            let a = try made.element("a", p)
            func found(_ classes: String) -> [WHATWG.DOM.Node] {
                made.forest.elements(classes: WHATWG.DOM.Tokens(classes), in: a)
            }
            #expect(found("aaa") == [p[0], p[1]])
            #expect(found("ccc bbb") == [p[2]])
            #expect(found("aaa,bbb").isEmpty)
            #expect(found(" ").isEmpty)
            #expect(found("AAA").isEmpty)
            made.forest.set(.quirks, of: made.document)
            #expect(found("AAA") == [p[0], p[1]])
        }
    }
#endif
