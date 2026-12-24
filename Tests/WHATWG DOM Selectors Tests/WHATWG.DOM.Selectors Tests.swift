#if Selectors
    import Testing
    import W3C_CSS
    import W3C_CSS_Selectors
    import WHATWG_DOM
    import WHATWG_DOM_Forest
    import WHATWG_DOM_Selectors

    @Suite struct `WHATWG.DOM.Selectors Tests` {

        @Test func `a selector as a value matches as its text does`() throws {
            let made = try Fixture(
                element("ul", ["id": "u"], element("li", ["id": "one", "class": "on"]), element("li", ["id": "two"]))
            )
            let value = W3C.CSS.Selector.type("ul").child(.type("li").not(.class("on")))
            let selectors = try WHATWG.DOM.Selectors(value)
            #expect(made.ids(made.forest.elements(matching: selectors, in: made.document)) == ["two"])
            #expect(try made.found(value.description) == ["two"])
            let list = try WHATWG.DOM.Selectors([.id("one"), .class("on")])
            #expect(made.ids(made.forest.elements(matching: list, in: made.document)) == ["one"])
        }

        @Test func `text that is not a selector list is refused`() {
            for text in ["", "p,", "p >", "[a=]", ":nope(", ":has(:has(p))"] {
                #expect(throws: WHATWG.DOM.Selectors.Error.self) { try WHATWG.DOM.Selectors(parsing: text) }
            }
        }

        @Test func `a selector a tree cannot answer is refused`() {
            #expect(throws: WHATWG.DOM.Selectors.Error.undeclared(prefix: "svg")) {
                try WHATWG.DOM.Selectors(parsing: "svg|a")
            }
            #expect(throws: WHATWG.DOM.Selectors.Error.undeclared(prefix: "x")) {
                try WHATWG.DOM.Selectors(parsing: "p:not([x|href])")
            }
            #expect(throws: WHATWG.DOM.Selectors.Error.unsupported(pseudoClass: "checked")) {
                try WHATWG.DOM.Selectors(parsing: "input:checked")
            }
            #expect(throws: WHATWG.DOM.Selectors.Error.unsupported(pseudoClass: "nope")) {
                try WHATWG.DOM.Selectors(parsing: "div:has(:nope)")
            }
        }
    }
#endif
