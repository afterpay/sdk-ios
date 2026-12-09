//
//  CheckoutNavigationPolicyTests.swift
//  AfterpayTests
//
//  Created by Noah Alexander on 10/12/26.
//  Copyright © 2026 Afterpay. All rights reserved.
//

@testable import Afterpay
import Foundation
import XCTest

final class CheckoutNavigationPolicyTests: XCTestCase {

  func testIgnoresNSURLErrorCancelled() {
    let error = NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled)
    XCTAssertTrue(CheckoutNavigationPolicy.shouldIgnore(error))
  }

  func testIgnoresURLErrorCancelled() {
    let error = URLError(.cancelled)
    XCTAssertTrue(CheckoutNavigationPolicy.shouldIgnore(error))
  }

  func testIgnoresWebKitFrameLoadInterruptedByPolicyChange() {
    let error = NSError(domain: "WebKitErrorDomain", code: 102)
    XCTAssertTrue(CheckoutNavigationPolicy.shouldIgnore(error))
  }

  func testDoesNotIgnoreRealNetworkErrors() {
    let errors: [Error] = [
      NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet),
      NSError(domain: NSURLErrorDomain, code: NSURLErrorTimedOut),
      NSError(domain: NSURLErrorDomain, code: NSURLErrorCannotFindHost),
      NSError(domain: NSURLErrorDomain, code: NSURLErrorSecureConnectionFailed),
      NSError(domain: "WebKitErrorDomain", code: 101),
    ]

    for error in errors {
      XCTAssertFalse(CheckoutNavigationPolicy.shouldIgnore(error))
    }
  }

  func testIdentifiesExternalSchemes() {
    let externalURLs = [
      "cashapp://pay",
      "cashme://authorize",
      "CashApp://pay",
      "itms-apps://apps.apple.com/app/cash-app/id711923939",
      "tel:18005551234",
      "mailto:support@afterpay.com",
    ].compactMap(URL.init(string:))

    XCTAssertEqual(externalURLs.count, 6)

    for url in externalURLs {
      XCTAssertTrue(CheckoutNavigationPolicy.hasExternalScheme(url), "Expected external: \(url)")
    }
  }

  func testKeepsInternalSchemesInWebView() {
    let internalURLs = [
      "https://portal.afterpay.com/v2/checkout/en-US/us",
      "https://cash.app/customer-request/123",
      "HTTP://portal.sandbox.afterpay.com",
      "about:blank",
      "data:text/html,<html></html>",
      "blob:https://portal.afterpay.com/1234",
      "javascript:void(0)",
    ].compactMap(URL.init(string:))

    XCTAssertEqual(internalURLs.count, 7)

    for url in internalURLs {
      XCTAssertFalse(CheckoutNavigationPolicy.hasExternalScheme(url), "Expected internal: \(url)")
    }
  }

  func testTreatsMissingSchemeAsInternal() throws {
    let relativeURL = try XCTUnwrap(URL(string: "/checkout/return"))
    XCTAssertNil(relativeURL.scheme)
    XCTAssertFalse(CheckoutNavigationPolicy.hasExternalScheme(relativeURL))
  }

  func testShouldOpenExternallyForNewWindowNavigation() throws {
    let httpsURL = try XCTUnwrap(URL(string: "https://cash.app/customer-request/123"))
    XCTAssertTrue(CheckoutNavigationPolicy.shouldOpenExternally(httpsURL, isNewWindow: true))
  }

  func testShouldOpenExternallyForSameWindowNavigation() throws {
    let httpsURL = try XCTUnwrap(URL(string: "https://cash.app/customer-request/123"))
    let customSchemeURL = try XCTUnwrap(URL(string: "cashapp://pay"))

    XCTAssertFalse(CheckoutNavigationPolicy.shouldOpenExternally(httpsURL, isNewWindow: false))
    XCTAssertTrue(CheckoutNavigationPolicy.shouldOpenExternally(customSchemeURL, isNewWindow: false))
  }

}
