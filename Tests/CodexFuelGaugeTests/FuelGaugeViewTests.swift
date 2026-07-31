import Testing
@testable import CodexFuelGauge

struct FuelGaugeViewTests {
    @Test func usesTheWholeSightGlassForTheExactRemainingPercentage() {
        #expect(FuelGaugeView.fillFraction(remainingPercent: 53) == 0.53)
        #expect(FuelGaugeView.fillFraction(remainingPercent: 18) == 0.18)
    }

    @Test func clampsTheReagentAtBothEnds() {
        #expect(FuelGaugeView.fillFraction(remainingPercent: -10) == 0)
        #expect(FuelGaugeView.fillFraction(remainingPercent: 120) == 1)
    }

    @Test func rendersAnIndependentLiveIntegerReadout() {
        #expect(FuelGaugeView.displayPercent(for: 18.4) == "18%")
        #expect(FuelGaugeView.displayPercent(for: 18.5) == "19%")
    }

    @Test func movesTheLiveLabelAwayFromNearbyMajorGraduations() {
        #expect(FuelGaugeView.liveReadoutLabelOffset(for: 18) == 0)
        #expect(FuelGaugeView.liveReadoutLabelOffset(for: 19) < 0)
        #expect(FuelGaugeView.liveReadoutLabelOffset(for: 21) > 0)
    }

    @Test func pulsesThenSettlesIntoAmbientOpacity() {
        #expect(FuelGaugeView.reagentPulseIntensity(after: 0) == 0)
        #expect(FuelGaugeView.reagentPulseIntensity(after: 0.3) > 0.9)
        #expect(FuelGaugeView.reagentPulseIntensity(after: 0.7) == 0)
        #expect(FuelGaugeView.ambientOpacity(after: 0) == 1)
        #expect(FuelGaugeView.ambientOpacity(after: 4) == 0.72)
    }

    @Test func mapsQuotaRiskFromCyanToRed() {
        let full = FuelGaugeView.reagentColorComponents(for: 100)
        let healthy = FuelGaugeView.reagentColorComponents(for: 65)
        let caution = FuelGaugeView.reagentColorComponents(for: 25)
        let reserve = FuelGaugeView.reagentColorComponents(for: 10)
        let empty = FuelGaugeView.reagentColorComponents(for: 0)

        #expect(full.blue > full.red)
        #expect(healthy.green > healthy.red)
        #expect(caution.red > caution.green)
        #expect(caution.green > caution.blue)
        #expect(reserve.red > reserve.green)
        #expect(empty.red > empty.green)
    }
}
