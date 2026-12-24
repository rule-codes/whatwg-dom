#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Forest+Create Tests` {
        @Test func `each kind of node holds what it was made with`() throws {
            var forest = WHATWG.DOM.Forest()
            let document = forest.create(WHATWG.DOM.Document())
            let doctype = forest.create(try WHATWG.DOM.Doctype("html"), in: document)
            let fragment = forest.create(fragmentIn: document)
            let element = forest.create(try WHATWG.DOM.Name(element: "s:a", namespace: .svg), in: document)
            let text = forest.create(text: "t", in: document)
            let section = try forest.create(section: "d", in: document)
            let comment = forest.create(comment: "c", in: document)
            let instruction = forest.create(try WHATWG.DOM.Instruction("p", "i"), in: document)
            guard case .document = forest[document], case .doctype(let type) = forest[doctype],
                case .fragment = forest[fragment], case .element(let made) = forest[element],
                case .text("t") = forest[text], case .section("d") = forest[section],
                case .comment("c") = forest[comment], case .instruction(let pi) = forest[instruction]
            else {
                Issue.record("a node holds another kind than it was made with")
                return
            }
            #expect(type.name == "html")
            #expect(made.name == WHATWG.DOM.Name(local: "a", prefix: "s", namespace: .svg))
            #expect(pi.target == "p")
            for node in [doctype, fragment, element, text, section, comment, instruction] {
                #expect(forest.document(of: node) == document)
                #expect(forest.parent(of: node) == nil)
            }
        }

        @Test(arguments: [
            (WHATWG.DOM.Document(.html), "div", WHATWG.DOM.Namespace.html),
            (WHATWG.DOM.Document(.xhtml), "DiV", .html),
            (WHATWG.DOM.Document(), "DiV", nil),
        ])
        func `an element by local name follows its document`(
            properties: WHATWG.DOM.Document,
            local: String,
            namespace: WHATWG.DOM.Namespace?
        ) throws {
            var forest = WHATWG.DOM.Forest()
            let document = forest.create(properties)
            let element = try forest.create(element: "DiV", in: document)
            guard case .element(let made) = forest[element] else {
                Issue.record("no element was made")
                return
            }
            #expect(made.name == WHATWG.DOM.Name(local: local, namespace: namespace))
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try forest.create(element: "1", in: document) }
        }

        @Test func `an element can be made with its attributes`() {
            var forest = WHATWG.DOM.Forest()
            let document = forest.create(WHATWG.DOM.Document(.html))
            let attributes = [
                WHATWG.DOM.Attribute(WHATWG.DOM.Name(local: "id"), "a"),
                WHATWG.DOM.Attribute(WHATWG.DOM.Name(local: "href", prefix: "xlink", namespace: .xlink), "#b"),
            ]
            let element = forest.create(WHATWG.DOM.Name(local: "use", namespace: .svg), attributes, in: document)
            #expect(forest.attributes(of: element) == attributes)
            #expect(forest.id(of: element) == "a")
        }

        @Test func `a CDATA section is for XML documents and does not hold its own end`() throws {
            var forest = WHATWG.DOM.Forest()
            let html = forest.create(WHATWG.DOM.Document(.html))
            let xml = forest.create(WHATWG.DOM.Document())
            #expect(throws: WHATWG.DOM.Error.notSupported) { try forest.create(section: "", in: html) }
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try forest.create(section: "a]]>\u{301}", in: xml) }
        }
    }
#endif
