enum ConnectionStatus {
  disconnected,  // Has WiFi, captive portal reachable, but not logged in
  national,      // Logged in, national only
  international, // Logged in, full internet
  noNetwork,     // No WiFi or no connection at all
  noAdsl,        // WiFi connected, but captive portal unreachable (ADSL down)
}
