import Flutter
import UIKit

/// Registers the native bar and answers the Liquid Glass capability probe.
public class AdvancedGlassNavPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "advanced_glass_nav_bar",
      binaryMessenger: registrar.messenger()
    )
    let instance = AdvancedGlassNavPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
    registrar.register(
      NativeGlassBarFactory(messenger: registrar.messenger()),
      withId: "advanced_glass_nav_bar/native_bar"
    )
  }

  public func handle(
    _ call: FlutterMethodCall,
    result: @escaping FlutterResult
  ) {
    switch call.method {
    case "isLiquidGlassSupported":
      if #available(iOS 26.0, *) {
        result(true)
      } else {
        result(false)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
