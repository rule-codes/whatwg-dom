#if Selectors
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest
    import WHATWG_DOM_Selectors

    @Suite struct `WHATWG.DOM.Forest+Selectors Tests` {

        private func page() throws -> Fixture {
            try Fixture(
                element(
                    "html",
                    ["id": "html", "lang": "en"],
                    element(
                        "body",
                        ["id": "body"],
                        element(
                            "div",
                            ["id": "a", "class": "box"],
                            element("p", ["id": "p1", "class": "lead x"], .text("one")),
                            element("p", ["id": "p2"], .comment("only a comment")),
                            element("span", ["id": "s1"], .text(" "))
                        ),
                        element(
                            "div",
                            ["id": "b"],
                            element("p", ["id": "p3"]),
                            element("div", ["id": "c", "class": "box"], element("p", ["id": "p4"], element("em", ["id": "e"])))
                        )
                    )
                )
            )
        }

        @Test func `an element matches a selector or does not`() throws {
            let made = try page()
            let box = try WHATWG.DOM.Selectors(parsing: "body > div.box")
            #expect(made.forest.matches(try made["a"], box))
            #expect(!made.forest.matches(try made["b"], box))
            #expect(!made.forest.matches(try made["c"], box))
            #expect(!made.forest.matches(made.document, try WHATWG.DOM.Selectors(parsing: "*")))
        }

        @Test func `the first and all matches are below the node in tree order and each once`() throws {
            let made = try page()
            let paragraphs = try WHATWG.DOM.Selectors(parsing: "p, .lead, div p")
            #expect(try made.found("p, .lead, div p") == ["p1", "p2", "p3", "p4"])
            #expect(made.forest.element(matching: paragraphs, in: made.document) == (try made["p1"]))
            #expect(made.forest.element(matching: paragraphs, in: try made["b"]) == (try made["p3"]))
            #expect(made.forest.element(matching: paragraphs, in: try made["e"]) == nil)
            #expect(try made.found("div", in: "b") == ["c"])
        }

        @Test func `an ancestor outside the node counts, and scope is the node`() throws {
            let made = try page()
            #expect(try made.found("body div p", in: "c") == ["p4"])
            #expect(try made.found(":scope > p", in: "b") == ["p3"])
            #expect(try made.found("& > p", in: "b") == ["p3"])
            #expect(try made.found(":scope p", in: "b") == ["p3", "p4"])
            #expect(try made.found(":scope") == ["html"])
        }

        @Test func `closest is the nearest inclusive ancestor that matches`() throws {
            let made = try page()
            func closest(_ selectors: String, from id: String) throws -> [String] {
                let found = made.forest.closest(
                    matching: try WHATWG.DOM.Selectors(parsing: selectors),
                    from: try made[id]
                )
                return made.ids(found.map { [$0] } ?? [])
            }
            #expect(try closest(".box", from: "e") == ["c"])
            #expect(try closest("div:not(.box)", from: "e") == ["b"])
            #expect(try closest("em", from: "e") == ["e"])
            #expect(try closest(":scope", from: "e") == ["e"])
            #expect(try closest("span", from: "e") == [])
        }

        @Test func `every combinator`() throws {
            let made = try page()
            #expect(try made.found("body p") == ["p1", "p2", "p3", "p4"])
            #expect(try made.found("body > div > p") == ["p1", "p2", "p3"])
            #expect(try made.found("p + p") == ["p2"])
            #expect(try made.found("p ~ span") == ["s1"])
            #expect(try made.found("p + span") == ["s1"])
            #expect(try made.found("p.lead + span") == [])
            #expect(try made.found("p.lead ~ span") == ["s1"])
            #expect(try made.found("body > div div > p > em") == ["e"])
            #expect(try made.found("col || td") == [])
        }

        @Test func `a chain that cannot match is refused without trying every path`() throws {
            var made = try Fixture(element("div", ["id": "root"]))
            var parent = try made["root"]
            for _ in 0..<1_000 {
                let child = try made.forest.create(element: "div", in: made.document)
                try made.forest.append(child, to: parent)
                parent = child
            }
            let chain = "section " + String(repeating: "div ", count: 30) + "div"
            #expect(try made.found(chain).isEmpty)
            #expect(try made.found("div > div div div").count == 998)
        }

        @Test func `the structural pseudo-classes`() throws {
            let made = try page()
            #expect(try made.found(":root") == ["html"])
            #expect(try made.found("p:empty") == ["p2", "p3"])
            #expect(try made.found("span:empty") == [])
            #expect(try made.found("p:first-child") == ["p1", "p3", "p4"])
            #expect(try made.found("div:last-child") == ["b", "c"])
            #expect(try made.found("p:only-child") == ["p4"])
            #expect(try made.found("p:first-of-type") == ["p1", "p3", "p4"])
            #expect(try made.found("p:last-of-type") == ["p2", "p3", "p4"])
            #expect(try made.found("span:only-of-type") == ["s1"])
            #expect(try made.found("#a > :nth-child(odd)") == ["p1", "s1"])
            #expect(try made.found("#a > :nth-child(-n+2)") == ["p1", "p2"])
            #expect(try made.found("#a > :nth-child(3)") == ["s1"])
            #expect(try made.found("#a > :nth-last-child(1)") == ["s1"])
            #expect(try made.found("#a > p:nth-of-type(even)") == ["p2"])
            #expect(try made.found("#a > p:nth-last-of-type(2)") == ["p1"])
            #expect(try made.found("#a > :nth-child(2 of p)") == ["p2"])
            #expect(try made.found("#a > :nth-last-child(1 of p)") == ["p2"])
            #expect(try made.found("#a > :nth-child(n+9223372036854775807)") == [])
            #expect(try made.found("#a > :nth-child(-n-9223372036854775807)") == [])
        }

        @Test func `is, where, not and has`() throws {
            let made = try page()
            #expect(try made.found(":is(#p1, span, ::before)") == ["p1", "s1"])
            #expect(try made.found(":where(.box) > p") == ["p1", "p2", "p4"])
            #expect(try made.found(":is(:unknown, #e)") == ["e"])
            #expect(try made.found("p:not(.lead, :empty)") == ["p4"])
            #expect(try made.found("div:has(em)") == ["b", "c"])
            #expect(try made.found("div:has(> p > em)") == ["c"])
            #expect(try made.found("p:has(+ p)") == ["p1"])
            #expect(try made.found("p:has(~ span)") == ["p1", "p2"])
            #expect(try made.found("div:has(+ div em)") == ["a"])
            #expect(try made.found("div:has(~ div > p)") == ["a"])
            #expect(try made.found("em:has(*)") == [])
            #expect(try made.found("div:has(body p)") == [])
        }

        @Test func `lang follows the nearest language by extended filtering`() throws {
            let made = try Fixture(
                element(
                    "html",
                    ["id": "html", "lang": "de-Latn-DE"],
                    element("p", ["id": "inherited"]),
                    element("p", ["id": "swiss", "lang": "de-CH"]),
                    element("p", ["id": "private", "lang": "de-x-DE"]),
                    element("p", ["id": "unknown", "lang": ""])
                )
            )
            #expect(try made.found(":lang(de-DE)") == ["html", "inherited"])
            #expect(try made.found("p:lang(DE)") == ["inherited", "swiss", "private"])
            #expect(try made.found(":lang(\"*-CH\")") == ["swiss"])
            #expect(try made.found(":lang(fr, de-CH)") == ["swiss"])
            #expect(try made.found(":lang(\"\")") == ["unknown"])
        }

        @Test func `a pseudo-class of a live page matches nothing`() throws {
            let made = try Fixture(element("a", ["id": "link", "href": "#"]))
            for name in ["hover", "active", "focus", "focus-visible", "focus-within", "visited", "target"] {
                #expect(try made.found("a:\(name)") == [])
                #expect(try made.found("a:not(:\(name))") == ["link"])
            }
            #expect(try made.found(":link") == ["link"])
            #expect(try made.found("a:any-link") == ["link"])
            #expect(try made.found("a::before") == [])
        }

        @Test func `attribute operators`() throws {
            let made = try Fixture(
                element("div", ["id": "d", "data-v": "Alpha beta-gamma", "data-lang": "en-US", "data-none": ""])
            )
            func matches(_ selectors: String) throws -> Bool { try !made.found(selectors).isEmpty }
            #expect(try matches("[data-v]"))
            #expect(try matches("[data-v='Alpha beta-gamma']"))
            #expect(try !matches("[data-v='alpha beta-gamma']"))
            #expect(try matches("[data-v~=beta-gamma]"))
            #expect(try !matches("[data-v~='Alpha beta-gamma']"))
            #expect(try !matches("[data-none~='']"))
            #expect(try matches("[data-lang|=en]"))
            #expect(try !matches("[data-lang|=e]"))
            #expect(try matches("[data-v^=Al]"))
            #expect(try matches("[data-v$=gamma]"))
            #expect(try matches("[data-v*='a b']"))
            #expect(try !matches("[data-v^='']"))
            #expect(try !matches("[data-v$='']"))
            #expect(try !matches("[data-v*='']"))
            #expect(try matches("[data-v^=alpha i]"))
            #expect(try matches("[*|data-v]"))
            #expect(try matches("[|data-v]"))
        }

        @Test func `an HTML document folds the case of names and of some values`() throws {
            let html = try Fixture(element("input", ["id": "i", "type": "Text", "name": "Q"]))
            #expect(try html.found("INPUT[TYPE=text]") == ["i"])
            #expect(try html.found("[type=text s]") == [])
            #expect(try html.found("[name=q]") == [])
            let xml = try Fixture(element("Input", ["id": "i", "Type": "Text"]), .xml)
            #expect(try xml.found("Input[Type=Text]") == ["i"])
            #expect(try xml.found("input") == [])
            #expect(try xml.found("[type]") == [])
            #expect(try xml.found("[Type=text]") == [])
        }

        @Test func `classes and ids fold case in quirks mode only`() throws {
            var made = try Fixture(element("p", ["id": "Name", "class": "Lead"]))
            #expect(try made.found(".lead") == [])
            #expect(try made.found("#name") == [])
            made.forest.set(.quirks, of: made.document)
            #expect(try made.found(".lead") == ["Name"])
            #expect(try made.found("#name") == ["Name"])
        }

        @Test func `a namespace is any or none, and foreign names keep their case`() throws {
            var made = try Fixture(element("div", ["id": "d"]))
            let svg = made.forest.create(
                WHATWG.DOM.Name(local: "foreignObject", namespace: .svg),
                [WHATWG.DOM.Attribute(WHATWG.DOM.Name(local: "id"), "f")],
                in: made.document
            )
            try made.forest.append(svg, to: try made["d"])
            #expect(try made.found("foreignObject") == ["f"])
            #expect(try made.found("foreignobject") == [])
            #expect(try made.found("*|foreignObject") == ["f"])
            #expect(try made.found("|foreignObject") == [])
        }
    }
#endif
