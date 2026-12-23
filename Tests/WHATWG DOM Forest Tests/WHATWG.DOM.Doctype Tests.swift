#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Doctype Tests` {
        @Test(arguments: ["", "html", "1foo", "a:b:c", "a/b", "<"])
        func `a doctype takes any name without a space, null or greater-than sign`(name: String) throws {
            let doctype = try WHATWG.DOM.Doctype(name, publicID: "p", systemID: "s")
            #expect(doctype.name == name)
            #expect(doctype.publicID == "p")
            #expect(doctype.systemID == "s")
        }

        @Test(arguments: ["a b", "a\u{0}", "a>", "a\n"])
        func `any other doctype name is refused`(name: String) {
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try WHATWG.DOM.Doctype(name) }
        }
    }
#endif
