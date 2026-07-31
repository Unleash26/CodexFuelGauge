import Testing
@testable import CodexFuelGauge

struct FuelGaugeViewTests {
    @Test func fillsFiveTwentyPercentSegments() {
        #expect(FuelGaugeView.fillFraction(forSegment: 0, remainingPercent: 53) == 1)
        #expect(FuelGaugeView.fillFraction(forSegment: 1, remainingPercent: 53) == 1)
        #expect(FuelGaugeView.fillFraction(forSegment: 2, remainingPercent: 53) == 0.65)
        #expect(FuelGaugeView.fillFraction(forSegment: 3, remainingPercent: 53) == 0)
        #expect(FuelGaugeView.fillFraction(forSegment: 4, remainingPercent: 53) == 0)
    }

    @Test func clampsFillAtBothEnds() {
        #expect(FuelGaugeView.fillFraction(forSegment: 0, remainingPercent: -10) == 0)
        #expect(FuelGaugeView.fillFraction(forSegment: 4, remainingPercent: 120) == 1)
    }
}
