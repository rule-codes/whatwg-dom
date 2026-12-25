#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Node.Content Tests` {
        @Test func `values compare their strings by code units and equal values hash alike`() throws {
            let composed = "\u{E9}"
            let decomposed = "e\u{301}"
            #expect(WHATWG.DOM.Node.Content.text(composed) != .text(decomposed))
            #expect(WHATWG.DOM.Node.Content.comment(composed) != .comment(decomposed))
            #expect(WHATWG.DOM.Tokens(composed) != WHATWG.DOM.Tokens(decomposed))
            #expect(try WHATWG.DOM.Doctype(composed) != WHATWG.DOM.Doctype(decomposed))
            #expect(try WHATWG.DOM.Instruction("a", composed) != WHATWG.DOM.Instruction("a", decomposed))

            let text = WHATWG.DOM.Node.Content.text("a")
            #expect(Set([text, text, .section("a"), .fragment, .document(.init())]).count == 4)
        }
    }
#endif
