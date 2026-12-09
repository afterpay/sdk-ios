//
//  CheckoutNavigationPolicy.swift
//  Afterpay
//
//  Created by Noah Alexander on 10/12/26.
//  Copyright © 2026 Afterpay. All rights reserved.
//

import Foundation

enum CheckoutNavigationPolicy {

  private static let internalSchemes: Set<String> = [
    "http",
    "https",
    "about",
    "data",
    "blob",
    "javascript",
  ]

  // Mirrors macOS WebKit's WebKitErrorFrameLoadInterruptedByPolicyChange (102),
  // which is not exposed in iOS public WebKit headers.
  private static let webKitErrorDomain = "WebKitErrorDomain"
  private static let frameLoadInterruptedByPolicyChangeCode = 102

  static func shouldOpenExternally(_ url: URL, isNewWindow: Bool) -> Bool {
    isNewWindow || hasExternalScheme(url)
  }

  static func hasExternalScheme(_ url: URL) -> Bool {
    guard let scheme = url.scheme?.lowercased(), !scheme.isEmpty else {
      return false
    }

    return !internalSchemes.contains(scheme)
  }

  static func shouldIgnore(_ error: Error) -> Bool {
    let nsError = error as NSError

    if nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled {
      return true
    }

    if nsError.domain == webKitErrorDomain && nsError.code == frameLoadInterruptedByPolicyChangeCode {
      return true
    }

    return false
  }

}
