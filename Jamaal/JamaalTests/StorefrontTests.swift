//
//  StorefrontTests.swift
//  JamaalTests
//

import Foundation
import Testing
import JamaalCore
@testable import Jamaal

/// A store that can't be reached: no answer, so the last one stands.
@MainActor
private struct OfflineStore: StoreClient {
    func offers() async -> [StoreOffer] { [] }
    func entitlement() async -> StoreEntitlement? { nil }
    func originalDownload() async -> Date? { nil }
    func purchase(_ plan: SubscriptionPlan) async -> PurchaseOutcome { .failed }
    func restore() async -> Bool { false }
    func changes() -> AsyncStream<Void> { AsyncStream { _ in } }
}

/// A store that reports which environment the app is running in.
@MainActor
private struct EnvironmentStore: StoreClient {
    let environmentValue: StoreEnvironment?
    func offers() async -> [StoreOffer] { [] }
    func entitlement() async -> StoreEntitlement? { nil }
    func originalDownload() async -> Date? { nil }
    func environment() async -> StoreEnvironment? { environmentValue }
    func purchase(_ plan: SubscriptionPlan) async -> PurchaseOutcome { .failed }
    func restore() async -> Bool { false }
    func changes() -> AsyncStream<Void> { AsyncStream { _ in } }
}

@MainActor
struct StorefrontTests {

    private let utc = TimeZone(identifier: "UTC")!
    private var boundary: DayBoundary { DayBoundary(rolloverMinute: 0, timeZone: utc) }
    private func at(_ day: Int, _ hour: Int = 9) -> Date { boundary.instant(of: CalendarDate(year: 2026, month: 10, day: day)!, atMinute: hour * 60) }

    private func defaults() -> UserDefaults {
        let suite = "StorefrontTests-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    private func settings(firstLaunch: Date) -> UserSettings { let s = UserSettings(); s.firstLaunchAt = firstLaunch; return s }

    // MARK: Access

    @Test func theTrialCountsLogicalDaysFromTheFirstLaunch() async {
        let store = Storefront(client: FakeStoreClient(), defaults: defaults(), accessOverride: nil)
        await store.refresh()
        let s = settings(firstLaunch: at(1))
        #expect(store.access(settings: s, boundary: boundary, now: at(1)) == .trial(daysLeft: 14))
        #expect(store.access(settings: s, boundary: boundary, now: at(6)) == .trial(daysLeft: 9))
        #expect(store.access(settings: s, boundary: boundary, now: at(14)) == .trial(daysLeft: 1))
        #expect(store.access(settings: s, boundary: boundary, now: at(15)) == .readOnly)
    }

    /// A TestFlight beta can't sell a subscription yet, so a tester must not be locked out of planning when the trial ends.
    @Test func aBetaBuildKeepsFullAccessDuringAndLongAfterTheTrial() async {
        let store = Storefront(client: FakeStoreClient(), defaults: defaults(), accessOverride: nil, isBeta: true)
        await store.refresh()
        let s = settings(firstLaunch: at(1))
        #expect(store.access(settings: s, boundary: boundary, now: at(1)) == .subscribed, "no trial countdown either")
        #expect(store.access(settings: s, boundary: boundary, now: at(15)) == .subscribed)
        #expect(store.access(settings: s, boundary: boundary, now: at(29)) == .subscribed)
    }

    /// A beta can opt in, on one device, to trying a purchase in the sandbox (#348). Access stays full, so the trial is not claimed and
    /// nothing locks, whichever way the switch and the subscription are.
    @Test func purchaseTestingIsOffByDefaultAndRememberedOnThisDevice() {
        let d = defaults()
        let store = Storefront(client: FakeStoreClient(), defaults: d, accessOverride: nil, isBeta: true)
        #expect(!store.purchaseTesting && !store.canTestPurchases)
        store.purchaseTesting = true
        #expect(store.canTestPurchases)
        #expect(Storefront(client: FakeStoreClient(), defaults: d, accessOverride: nil, isBeta: true).purchaseTesting, "it is still on after a relaunch")
    }

    @Test func theSwitchDoesNothingOutsideABeta() {
        let d = defaults()
        let store = Storefront(client: FakeStoreClient(), defaults: d, accessOverride: nil, isBeta: false)
        store.purchaseTesting = true
        #expect(!store.canTestPurchases)
    }

    @Test func buyingInABetaWithTestingOnShowsTheSubscriptionAndStillGivesFullAccess() async {
        let store = Storefront(client: FakeStoreClient(), defaults: defaults(), accessOverride: nil, isBeta: true)
        store.purchaseTesting = true
        await store.refresh()
        let s = settings(firstLaunch: at(1))
        #expect(!store.entitlementActive)
        #expect(store.access(settings: s, boundary: boundary, now: at(29)) == .subscribed, "full access without a subscription")
        await store.purchase(.monthly)
        #expect(store.entitlementActive, "the purchase is recorded")
        #expect(store.access(settings: s, boundary: boundary, now: at(29)) == .subscribed)
    }

    @Test func anAppStoreBuildStillGoesReadOnlyWhenTheTrialEnds() async {
        let store = Storefront(client: FakeStoreClient(), defaults: defaults(), accessOverride: nil, isBeta: false)
        await store.refresh()
        #expect(store.access(settings: settings(firstLaunch: at(1)), boundary: boundary, now: at(15)) == .readOnly)
    }

    @Test func theStoresOriginalDownloadNeverRestartsTheTrial() async {
        let store = Storefront(client: FakeStoreClient(originalDownload: at(1)), defaults: defaults(), accessOverride: nil)
        await store.refresh()
        let reinstalled = settings(firstLaunch: at(10))                       // a fresh install on day 10
        #expect(store.trialStart(settings: reinstalled, boundary: boundary) == CalendarDate(year: 2026, month: 10, day: 1))
        #expect(store.access(settings: reinstalled, boundary: boundary, now: at(16)) == .readOnly)
    }

    @Test func aSubscriptionLiftsEverythingAtOnce() async {
        let fake = FakeStoreClient()
        let store = Storefront(client: fake, defaults: defaults(), accessOverride: nil)
        await store.refresh()
        let s = settings(firstLaunch: at(1))
        #expect(store.access(settings: s, boundary: boundary, now: at(20)) == .readOnly)
        await store.purchase(.monthly)
        #expect(store.entitlementActive && store.renewsOn != nil)
        #expect(store.access(settings: s, boundary: boundary, now: at(20)) == .subscribed)
    }

    @Test func aFailedLookupNeverLocksSomeoneWhoWasSubscribed() async {
        let d = defaults()
        let online = Storefront(client: FakeStoreClient(active: true), defaults: d, accessOverride: nil)
        await online.refresh()
        #expect(online.entitlementActive)
        let offline = Storefront(client: OfflineStore(), defaults: d, accessOverride: nil)           // same device, no connection
        #expect(offline.entitlementActive)                                       // the last answer stands from the first moment
        await offline.refresh()
        #expect(offline.entitlementActive)
        let neverSubscribed = Storefront(client: OfflineStore(), defaults: defaults(), accessOverride: nil)
        await neverSubscribed.refresh()
        #expect(!neverSubscribed.entitlementActive)
    }

    @Test func anExpiryTakesEffectOnceTheStoreConfirmsIt() async {
        let d = defaults()
        let fake = FakeStoreClient(active: true)
        let store = Storefront(client: fake, defaults: d, accessOverride: nil)
        await store.refresh()
        fake.active = false
        await store.refresh()
        #expect(!store.entitlementActive && store.renewsOn == nil)
        #expect(!Storefront(client: OfflineStore(), defaults: d, accessOverride: nil).entitlementActive)    // and that is what is remembered
    }

    @Test func restoringWithNothingToRestoreSaysSoCalmly() async {
        let store = Storefront(client: FakeStoreClient(), defaults: defaults(), accessOverride: nil)
        await store.restore()
        #expect(store.message == "No earlier purchase was found for this Apple ID.")
        let offline = Storefront(client: OfflineStore(), defaults: defaults(), accessOverride: nil)
        await offline.restore()
        #expect(offline.message == "Couldn't reach the App Store. Try again in a moment.")
        let subscribed = Storefront(client: FakeStoreClient(active: true), defaults: defaults(), accessOverride: nil)
        await subscribed.restore()
        #expect(subscribed.message == nil)
    }

    @Test func theFailedPurchaseSaysNothingWasCharged() async {
        let store = Storefront(client: OfflineStore(), defaults: defaults(), accessOverride: nil)
        await store.purchase(.yearly)
        #expect(store.message == "That didn't go through. Nothing was charged. Try again in a moment.")
        #expect(!store.entitlementActive)
    }

    // MARK: The paywall's and banner's memory

    @Test func thePaywallAndTheTrialBannerRememberTheirDayOnThisDevice() {
        let d = defaults()
        let store = Storefront(client: FakeStoreClient(), defaults: d, accessOverride: nil)
        let day = CalendarDate(year: 2026, month: 10, day: 15)!
        #expect(store.paywallShownOn() == nil && store.trialBannerDismissedOn() == nil)
        store.markPaywallShown(on: day)
        store.dismissTrialBanner(on: day)
        let again = Storefront(client: FakeStoreClient(), defaults: d, accessOverride: nil)
        #expect(again.paywallShownOn() == day && again.trialBannerDismissedOn() == day)
    }

    // MARK: Which build this is (#310)

    @Test func aSandboxEnvironmentMakesItABetaEvenIfTheReceiptSaidOtherwise() async {
        let store = Storefront(client: EnvironmentStore(environmentValue: .sandbox), defaults: defaults(), accessOverride: nil, isBeta: false)
        await store.refresh()
        #expect(store.isBeta, "the Mac TestFlight build, whose receipt looks like the App Store's")
        #expect(store.access(settings: settings(firstLaunch: at(1)), boundary: boundary, now: at(29)) == .subscribed)
    }

    @Test func aProductionEnvironmentMakesItARealBuildAgain() async {
        let store = Storefront(client: EnvironmentStore(environmentValue: .production), defaults: defaults(), accessOverride: nil, isBeta: true)
        await store.refresh()
        #expect(!store.isBeta)
        #expect(store.access(settings: settings(firstLaunch: at(1)), boundary: boundary, now: at(29)) == .readOnly)
    }

    /// A build from a `v` tag, installed from TestFlight (or run by App Review), is in StoreKit's sandbox, but it is the App Store build: the
    /// marker `ci_post_clone.sh` writes wins over what StoreKit says (#346, and #432 where the first StoreKit answer undid it).
    @Test func aSandboxEnvironmentDoesNotMakeAMarkedAppStoreBuildABeta() async {
        let store = Storefront(client: EnvironmentStore(environmentValue: .sandbox), defaults: defaults(), accessOverride: nil, isBeta: false, isMarkedAppStore: true)
        await store.refresh()
        #expect(!store.isBeta, "App Review and a TestFlight install of the release build run in the sandbox")
        #expect(store.access(settings: settings(firstLaunch: at(1)), boundary: boundary, now: at(29)) == .readOnly, "the real trial rules apply")
    }

    @Test func aMarkedAppStoreBuildThatWasGuessedABetaIsNotOneAfterStoreKitAnswers() async {
        let store = Storefront(client: EnvironmentStore(environmentValue: .sandbox), defaults: defaults(), accessOverride: nil, isBeta: true, isMarkedAppStore: true)
        await store.refresh()
        #expect(!store.isBeta)
    }

    @Test func anUnmarkedBuildInTheSandboxIsStillABeta() async {
        let store = Storefront(client: EnvironmentStore(environmentValue: .sandbox), defaults: defaults(), accessOverride: nil, isBeta: false, isMarkedAppStore: false)
        await store.refresh()
        #expect(store.isBeta)
    }

    @Test func aStoreThatCantSayLeavesWhatItAssumedAlone() async {
        let beta = Storefront(client: EnvironmentStore(environmentValue: nil), defaults: defaults(), accessOverride: nil, isBeta: true)
        await beta.refresh()
        #expect(beta.isBeta)
        let real = Storefront(client: EnvironmentStore(environmentValue: nil), defaults: defaults(), accessOverride: nil, isBeta: false)
        await real.refresh()
        #expect(!real.isBeta)
    }
}
