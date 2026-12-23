#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Namespace Tests` {
        @Test func `the empty string is no namespace`() {
            #expect(WHATWG.DOM.Namespace("") == nil)
        }

        @Test func `a namespace is its name, code point by code point`() {
            #expect(WHATWG.DOM.Namespace("http://www.w3.org/1999/xhtml") == .html)
            #expect(Set([WHATWG.DOM.Namespace.html, .html, .svg, .mathml, .xlink, .xml, .xmlns]).count == 6)
            #expect(WHATWG.DOM.Namespace("\u{E9}") != WHATWG.DOM.Namespace("e\u{301}"))
        }
    }
#endif
