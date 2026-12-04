defmodule StackBridge.Accounts.MicrosoftPhotoTest do
  use ExUnit.Case, async: true
  alias StackBridge.Accounts.MicrosoftPhoto

  test "photo fetch uses only own-profile Graph endpoint and transient bearer token" do
    jpeg = <<255, 216, 255, 1, 255, 217>>
    # A stub transport checks authorization without using or retaining real credentials.
    Req.Test.stub(__MODULE__, fn conn ->
      assert conn.host == "graph.microsoft.com"
      assert conn.request_path == "/v1.0/me/photo/$value"
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer synthetic"]
      Plug.Conn.send_resp(conn, 200, jpeg)
    end)

    assert MicrosoftPhoto.fetch("synthetic", plug: {Req.Test, __MODULE__}) == jpeg
  end

  test "missing photos, redirects, malformed bodies and excessive responses are optional failures" do
    for {status, body} <- [
          {404, "missing"},
          {302, "redirect"},
          {200, "html"},
          {200, <<255, 216, 255>> <> String.duplicate("x", 300_000)}
        ] do
      # Fixed responses exercise failure paths without contacting Microsoft.
      Req.Test.stub(__MODULE__, fn conn -> Plug.Conn.send_resp(conn, status, body) end)
      assert MicrosoftPhoto.fetch("synthetic", plug: {Req.Test, __MODULE__}) == nil
    end

    assert MicrosoftPhoto.fetch(nil) == nil
  end
end
