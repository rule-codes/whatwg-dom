#if Forest
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    @Suite struct `WHATWG.DOM.Instruction Tests` {
        @Test(arguments: ["xml:fail", ":", "_0", "A-B", "A\u{B7}A", "A\u{300}", "\u{2B3}A", "\u{10000}", "\u{EFFFF}"])
        func `a target is an XML name`(target: String) throws {
            let instruction = try WHATWG.DOM.Instruction(target, "x")
            #expect(instruction.target == target)
            #expect(instruction.data == "x")
        }

        @Test(arguments: ["", "-A", ".A", "0A", " A", "A B", "\u{AA}", "A\u{BA}", "\u{B7}A", "\u{D7}A", "\u{37E}", "\u{F0000}"])
        func `any other target is refused`(target: String) {
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try WHATWG.DOM.Instruction(target, "x") }
        }

        @Test(arguments: ["?>", "a?>b", "?>\u{301}"])
        func `data that ends the instruction is refused`(data: String) {
            #expect(throws: WHATWG.DOM.Error.invalidCharacter) { try WHATWG.DOM.Instruction("A", data) }
        }
    }
#endif
