"""
Chasm Agent - OpenClaw skill for playing Chasm text adventure.

This module provides a WebSocket client that can connect to a Chasm server,
spawn characters, and send commands.
"""

(require hyrule [unless])
(require hyrule.argmove [-> ->>])
(import hyrule [assoc])

(import asyncio)
(import json)
(import os)
(import websockets)
(import websockets.exceptions [ConnectionClosed])

(setv _websocket None
      _connected False
      _player-name None
      _state {"request-id" 0})


(defn _next-id []
  "Generate next request ID."
  (assoc _state "request-id" (+ (get _state "request-id") 1))
  (str (get _state "request-id")))


(defn _get-server-url []
  "Get WebSocket server URL from environment or default."
  (or (os.environ.get "CHASM_URL") "ws://localhost:8765"))


(defn :async _connect []
  "Connect to the WebSocket server."
  (global _websocket _connected)
  (try
    (setv _websocket (await (websockets.connect (_get-server-url))))
    (setv _connected True)
    {"status" "connected" "url" (_get-server-url)}
    (except [e Exception]
      {"status" "error" "message" (str e)})))


(defn :async _ensure-connected []
  "Ensure connection is established."
  (global _connected)
  (unless _connected
    (await (_connect))))


(defn :async _call [method [params None] [timeout 180]]
  "Make a JSON-RPC call."
  (global _websocket _connected)
  
  (await (_ensure-connected))
  
  (unless _connected
    (return {"error" "Not connected"}))
  
  (setv request-id (_next-id))
  
  (let [request {"jsonrpc" "2.0"
                 "method" method
                 "id" request-id}]
    (when params
      (assoc request "params" params))
    
    (try
      (await (.send _websocket (json.dumps request)))
      (let [response-raw (await (asyncio.wait-for (.recv _websocket) :timeout timeout))
            response (json.loads response-raw)]
        (if (:error response None)
            {"error" (:error response)}
            (:result response response)))
      (except [asyncio.TimeoutError]
        {"error" "Request timed out"})
      (except [ConnectionClosed]
        (setv _connected False)
        {"error" "Connection closed"})
      (except [e Exception]
        {"error" (str e)}))))


;; * Public API
;; -----------------------------------------------------------------------------

(defn :async chasm-connect [[url None]]
  "Connect to a Chasm server. Optionally specify URL."
  (global _websocket _connected)
  (when url
    (os.environ["CHASM_URL"] = url))
  ; Reset state for new connection
  (setv _websocket None)
  (setv _connected False)
  (await (_connect)))


(defn :async chasm-spawn [player-name [passphrase None] [character-card None]]
  "Spawn a character in the world."
  (global _player-name)
  (setv _player-name player-name)
  (let [params {"player" player-name}
        _ (when passphrase (assoc params "passphrase" passphrase))
        _ (when character-card (assoc params "character_card" character-card))
        result (await (_call "spawn" params))]
    result))


(defn :async chasm-send [input [stream False]]
  "Send a command to the game."
  (let [params {"input" input "stream" stream}]
    (await (_call "parse" params))))


(defn :async chasm-status []
  "Get current game state."
  (await (_call "status" {})))


(defn :async chasm-motd []
  "Get message of the day."
  (await (_call "motd" {})))


(defn :async chasm-disconnect []
  "Close the connection."
  (global _websocket _connected _player-name)
  (when _websocket
    (try
      (await (.close _websocket))
      (except [Exception] None)))
  (setv _websocket None)
  (setv _connected False)
  (setv _player-name None)
  {"status" "disconnected"})


;; * Convenience function for REPL/testing
;; -----------------------------------------------------------------------------

(defn :async play [player-name command [url None]]
  "One-shot: connect, spawn, send command, disconnect.
  Useful for quick tests."
  (await (chasm-connect url))
  (let [spawn-result (await (chasm-spawn player-name)]
    (if (:error spawn-result None)
        (do
          (await (chasm-disconnect))
          spawn-result)
        (let [result (await (chasm-send command))]
          (await (chasm-disconnect))
          result))))
