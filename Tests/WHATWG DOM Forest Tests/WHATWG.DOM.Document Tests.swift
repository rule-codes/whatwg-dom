#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Document Tests` {
        @Test func `a document is XML in standard mode unless told otherwise`() {
            let document = WHATWG.DOM.Document()
            #expect(document.kind == .xml)
            #expect(document.mode == .standard)
            #expect(WHATWG.DOM.Document(.html, mode: .limited).mode == .limited)
        }
    }
#endif
