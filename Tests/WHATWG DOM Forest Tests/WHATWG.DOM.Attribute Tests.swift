#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Attribute Tests` {
        @Test func `attributes are equal by name and value`() {
            let name = WHATWG.DOM.Name(local: "a")
            #expect(WHATWG.DOM.Attribute(name, "1") == WHATWG.DOM.Attribute(name, "1"))
            #expect(WHATWG.DOM.Attribute(name, "1") != WHATWG.DOM.Attribute(name, "2"))
            #expect(WHATWG.DOM.Attribute(name, "1") != WHATWG.DOM.Attribute(WHATWG.DOM.Name(local: "b"), "1"))
        }
    }
#endif
