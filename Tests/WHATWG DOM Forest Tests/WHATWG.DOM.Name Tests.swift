#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Name Tests` {
        @Test(arguments: [
            "foo", "f1oo", "f}oo", "f<oo", "\u{0BC6}foo", "\u{037E}foo", "xml", "_", "a=b",
        ])
        func `an element name takes what the standard allows`(qualified: String) throws {
            let name = try WHATWG.DOM.Name(element: qualified, namespace: nil)
            #expect(name.local == qualified)
            #expect(name.prefix == nil)
        }

        @Test(arguments: [
            "", "1foo", "}foo", "<foo", "foo>", "^^", "fo o", "fo\u{0C}o", "fo\u{0}o", "-foo", ".foo", ":foo", "foo:", ":", "a:0",
            "a:{", "_!",
        ])
        func `an element name with a forbidden character is refused`(qualified: String) {
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) {
                try WHATWG.DOM.Name(element: qualified, namespace: .svg)
            }
        }

        @Test func `a qualified name splits at its first colon`() throws {
            let name = try WHATWG.DOM.Name(element: "f:o:o", namespace: .svg)
            #expect(name.prefix == "f")
            #expect(name.local == "o:o")
            #expect(name.qualified == "f:o:o")
            #expect(try WHATWG.DOM.Name(element: "f::oo", namespace: .svg).local == ":oo")
            #expect(try WHATWG.DOM.Name(element: "0:a", namespace: .svg).prefix == "0")
            #expect(try WHATWG.DOM.Name(element: "a:\u{0300}", namespace: .svg).local == "\u{0300}")
        }

        @Test(arguments: ["f:oo", "xml:foo", "xmlns", "xmlns:foo"])
        func `a prefix without a namespace is refused`(qualified: String) {
            #expect(throws: WHATWG.DOM.Error.namespace) {
                try WHATWG.DOM.Name(element: qualified, namespace: nil)
            }
        }

        @Test func `the reserved prefixes go with their own namespaces only`() throws {
            #expect(throws: WHATWG.DOM.Error.namespace) { try WHATWG.DOM.Name(element: "xml:a", namespace: .svg) }
            #expect(throws: WHATWG.DOM.Error.namespace) { try WHATWG.DOM.Name(element: "xmlns:a", namespace: .svg) }
            #expect(throws: WHATWG.DOM.Error.namespace) { try WHATWG.DOM.Name(attribute: "foo", namespace: .xmlns) }
            #expect(throws: WHATWG.DOM.Error.namespace) { try WHATWG.DOM.Name(attribute: "f:xmlns", namespace: .xmlns) }
            #expect(try WHATWG.DOM.Name(element: "xml:a", namespace: .xml).prefix == "xml")
            #expect(try WHATWG.DOM.Name(attribute: "xmlns", namespace: .xmlns).prefix == nil)
            #expect(try WHATWG.DOM.Name(attribute: "xmlns:a", namespace: .xmlns).local == "a")
            #expect(try WHATWG.DOM.Name(element: "XMLNS:foo", namespace: .svg).prefix == "XMLNS")
        }

        @Test func `an attribute name may start with a digit but holds no equals sign`() throws {
            #expect(try WHATWG.DOM.Name(attribute: "1a", namespace: nil).local == "1a")
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try WHATWG.DOM.Name(attribute: "a=b", namespace: nil) }
        }

        @Test func `names are equal by code point, prefix included`() {
            #expect(WHATWG.DOM.Name(local: "\u{E9}") != WHATWG.DOM.Name(local: "e\u{301}"))
            #expect(WHATWG.DOM.Name(local: "a", prefix: "p", namespace: .svg) == WHATWG.DOM.Name(local: "a", prefix: "p", namespace: .svg))
            #expect(WHATWG.DOM.Name(local: "a", prefix: "p", namespace: .svg) != WHATWG.DOM.Name(local: "a", prefix: "q", namespace: .svg))
            #expect(WHATWG.DOM.Name(local: "a", prefix: "p", namespace: .svg) != WHATWG.DOM.Name(local: "a", namespace: .svg))
            #expect(WHATWG.DOM.Name(local: "a", namespace: .svg) != WHATWG.DOM.Name(local: "a"))
        }
    }
#endif
