#if Forest || Selectors
    import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        struct Slot {

            var content: WHATWG.DOM.Node.Content
            var document: WHATWG.DOM.Node
            var parent: WHATWG.DOM.Node?
            var first: WHATWG.DOM.Node?
            var last: WHATWG.DOM.Node?
            var previous: WHATWG.DOM.Node?
            var next: WHATWG.DOM.Node?

            init(_ content: WHATWG.DOM.Node.Content, document: WHATWG.DOM.Node) {
                self.content = content
                self.document = document
            }
        }
    }
#endif
