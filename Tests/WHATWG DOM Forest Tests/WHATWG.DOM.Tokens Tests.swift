#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Tokens Tests` {
        @Test func `the parser splits at ASCII whitespace and keeps the first of equals`() {
            let tokens = WHATWG.DOM.Tokens("  a\tb\u{0C}a\r\nc \u{0B}d ")
            #expect(tokens.elements == ["a", "b", "c", "\u{0B}d"])
            #expect(tokens.description == "a b c \u{0B}d")
            #expect(WHATWG.DOM.Tokens(" \n ").elements.isEmpty)
        }

        @Test func `insert, remove and toggle keep a set in order`() throws {
            var tokens = WHATWG.DOM.Tokens("a b")
            try tokens.insert("c")
            try tokens.insert("a")
            #expect(tokens.elements == ["a", "b", "c"])
            try tokens.remove("b")
            try tokens.remove("z")
            #expect(tokens.elements == ["a", "c"])
            #expect(try tokens.toggle("a") == false)
            #expect(try tokens.toggle("a") == true)
            #expect(tokens.elements == ["c", "a"])
            #expect(tokens.contains("a"))
            #expect(!tokens.contains("A"))
        }

        @Test func `replace puts the new token at the first place of either`() throws {
            var tokens = WHATWG.DOM.Tokens("a b c")
            #expect(try tokens.replace("c", with: "a"))
            #expect(tokens.elements == ["a", "b"])
            #expect(try tokens.replace("a", with: "b"))
            #expect(tokens.elements == ["b"])
            #expect(try tokens.replace("b", with: "x"))
            #expect(try tokens.replace("x", with: "x"))
            #expect(try !tokens.replace("q", with: "y"))
            #expect(tokens.elements == ["x"])
        }

        @Test func `an empty token is a syntax error and a spaced one an invalid character`() {
            var tokens = WHATWG.DOM.Tokens("a")
            #expect(throws: WHATWG.DOM.Error.syntax) { try tokens.insert("") }
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try tokens.remove("a b") }
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try tokens.toggle("\u{0C}") }
            #expect(throws: WHATWG.DOM.Error.syntax) { try tokens.replace(" ", with: "") }
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try tokens.replace("a", with: "\r\n") }
            #expect(tokens.elements == ["a"])
        }
    }
#endif
