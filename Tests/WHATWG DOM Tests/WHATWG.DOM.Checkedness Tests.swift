import Testing
import WHATWG_DOM

enum `WHATWG.DOM.Checkedness Tests` {}

extension `WHATWG.DOM.Checkedness Tests` {
    @Suite
    struct `Checkedness has two values` {
        @Test
        func `checked and unchecked differ`() {
            #expect(WHATWG.DOM.Checkedness.checked != .unchecked)
            #expect(WHATWG.DOM.Checkedness.checked == .checked)
        }

        @Test
        func `an indeterminate checkbox is still checked or unchecked`() {
            func name(_ value: WHATWG.DOM.Checkedness) -> String {
                switch value {
                case .checked: "checked"
                case .unchecked: "unchecked"
                }
            }
            #expect(name(.checked) == "checked")
            #expect(name(.unchecked) == "unchecked")
        }
    }
}
