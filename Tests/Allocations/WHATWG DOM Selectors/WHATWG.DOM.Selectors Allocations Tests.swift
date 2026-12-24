#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import W3C_CSS
    import W3C_CSS_Selectors
    import WHATWG_DOM
    import WHATWG_DOM_Selectors

    extension Allocations {

        @Test func `WHATWG.DOM.Selectors.init(_: W3C.CSS.Selector) allocates only the list`() {
            let selector = W3C.CSS.Selector.universal
            Self.record("WHATWG.DOM.Selectors.init(_: W3C.CSS.Selector)", expected: 1) {
                do {
                    Benchmark.consume(try WHATWG.DOM.Selectors(selector))
                } catch {}
            }
        }

        @Test func `WHATWG.DOM.Selectors.init(parsing:) allocates only what the W3C CSS parser does`() {
            let text = "a"
            Self.record("WHATWG.DOM.Selectors.init(parsing:)", expected: 4) {
                do {
                    Benchmark.consume(try WHATWG.DOM.Selectors(parsing: text))
                } catch {}
            }
        }
    }
#endif
