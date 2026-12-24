#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    extension Allocations {

        @Test func `WHATWG.DOM.Forest.create(_:) allocates only the storage of an empty forest`() {
            let document = WHATWG.DOM.Document()
            Self.record("WHATWG.DOM.Forest.create(_:)", expected: 1) {
                var forest = WHATWG.DOM.Forest()
                Benchmark.consume(forest.create(document))
            }
        }
    }
#endif
