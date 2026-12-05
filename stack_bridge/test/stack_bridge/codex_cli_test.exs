defmodule StackBridge.Coach.CodexCliTest do
  use ExUnit.Case, async: false
  alias StackBridge.Coach.CodexCli

  test "direct argv, isolated working directory, filtered environment and cleanup" do
    System.put_env("STACKBRIDGE_TEST_SECRET", "never-forward")
    on_exit(fn -> System.delete_env("STACKBRIDGE_TEST_SECRET") end)

    # Inspect the exact native-process boundary without invoking a model.
    runner = fn executable, args, directory, env, timeout ->
      assert executable == "synthetic-codex"
      assert timeout == 123
      assert "danger-full-access" in args
      assert "--ignore-user-config" in args
      assert "--ephemeral" in args
      assert "project_doc_max_bytes=0" in args
      assert "shell_tool" in args
      assert List.last(args) =~ "learner & $() text"
      assert {~c"STACKBRIDGE_TEST_SECRET", false} in env
      refute directory == File.cwd!()
      schema = argument(args, "--output-schema") |> File.read!() |> Jason.decode!()
      assert schema["type"] == "object"
      File.write!(argument(args, "--output-last-message"), ~s({"ok":true}))
      send(self(), {:directory, directory})
      :ok
    end

    assert {:ok, body} = CodexCli.request(payload(), config(runner))
    assert body["choices"] |> hd() |> get_in(["message", "content"]) == ~s({"ok":true})
    assert_received {:directory, directory}
    refute File.exists?(directory)
  end

  test "missing executable, disabled CLI, provider errors and malformed/oversized output fail safely" do
    assert {:error, :codex_unavailable} = CodexCli.request(payload(), allow_codex: false)

    assert {:error, :codex_unavailable} =
             CodexCli.request(payload(), allow_codex: true, codex_executable: "/missing/codex")

    for reason <- [:codex_timeout, :codex_failed, :codex_unavailable] do
      # The runner substitutes only process I/O; adapter error handling is real.
      runner = fn _, _, _, _, _ -> {:error, reason} end
      assert {:error, ^reason} = CodexCli.request(payload(), config(runner))
    end

    for content <- ["not-json", "[]", String.duplicate("x", 64_001)] do
      # Simulate a successful process whose final response is unsafe to consume.
      runner = fn _, args, _, _, _ ->
        File.write!(argument(args, "--output-last-message"), content)
        :ok
      end

      assert {:error, :codex_invalid_output} = CodexCli.request(payload(), config(runner))
    end
  end

  test "native process exit status, output bound and timeout are enforced" do
    # Native OS utilities exercise the real port on Windows and Unix CI alike.
    {exe, prefix} =
      if match?({:win32, _}, :os.type()),
        do:
          {System.find_executable("powershell.exe"),
           ["-NoProfile", "-NonInteractive", "-Command"]},
        else: {System.find_executable("sh"), ["-c"]}

    windows = match?({:win32, _}, :os.type())
    assert :ok = CodexCli.run(exe, prefix ++ ["exit 0"], System.tmp_dir!(), [], 10_000)

    assert {:error, :codex_failed} =
             CodexCli.run(exe, prefix ++ ["exit 7"], System.tmp_dir!(), [], 10_000)

    sleep = if windows, do: "Start-Sleep -Seconds 3", else: "sleep 3"

    assert {:error, :codex_timeout} =
             CodexCli.run(exe, prefix ++ [sleep], System.tmp_dir!(), [], 20)

    flood = if windows, do: "[Console]::Write(('x' * 140000))", else: "head -c 140000 /dev/zero"

    assert {:error, :codex_failed} =
             CodexCli.run(exe, prefix ++ [flood], System.tmp_dir!(), [], 10_000)
  end

  test "Coach dispatch uses CLI while preserving structured JSON validation" do
    original = Application.fetch_env!(:stack_bridge, :coach)
    on_exit(fn -> Application.put_env(:stack_bridge, :coach, original) end)
    # Assert dispatch selects CLI without touching the HTTP/Azure budget transport.
    runner = fn _, args, _, _, _ ->
      File.write!(argument(args, "--output-last-message"), ~s({"ok":true}))
      :ok
    end

    Application.put_env(:stack_bridge, :coach, config(runner) ++ [backend: :codex])

    assert {:ok, %{"ok" => true}} =
             StackBridge.Coach.generate(payload().messages, %{type: "object"})

    huge = [%{role: "user", content: String.duplicate("x", 33_000)}]
    assert {:error, :input_too_large} = StackBridge.Coach.generate(huge, %{type: "object"})
  end

  test "caller cancellation stops its own long-running native child" do
    path =
      Path.join(System.tmp_dir!(), "stackbridge-child-#{System.unique_integer([:positive])}.pid")

    on_exit(fn -> File.rm(path) end)

    {exe, args} =
      if match?({:win32, _}, :os.type()) do
        escaped = String.replace(path, "'", "''")

        {System.find_executable("powershell.exe"),
         [
           "-NoProfile",
           "-NonInteractive",
           "-Command",
           "[IO.File]::WriteAllText('#{escaped}', [string]$PID); Start-Sleep -Seconds 30"
         ]}
      else
        {System.find_executable("sh"), ["-c", "echo $$ > \"$1\"; sleep 30", "child", path]}
      end

    # Observe a real started child before killing the caller, not merely a
    # cancelled task that never reached native process startup.
    task = Task.async(fn -> CodexCli.run(exe, args, System.tmp_dir!(), [], 20_000) end)
    assert eventually(fn -> File.exists?(path) end)
    pid = path |> File.read!() |> String.trim()
    Task.shutdown(task, :brutal_kill)
    assert eventually(fn -> not alive?(pid) end)
  end

  # Poll only short-lived native cleanup, bounded to three seconds on busy CI.
  defp eventually(check, attempts \\ 30)
  defp eventually(check, 0), do: check.()
  # Keep the bound across retries rather than relying on an unbounded sleep.
  defp eventually(check, attempts) do
    if check.(),
      do: true,
      else:
        (
          Process.sleep(100)
          eventually(check, attempts - 1)
        )
  end

  # Query the exact synthetic PID, without enumerating unrelated process data.
  defp alive?(pid) do
    if match?({:win32, _}, :os.type()) do
      {output, _} = System.cmd("tasklist.exe", ["/FI", "PID eq #{pid}", "/FO", "CSV", "/NH"])
      String.contains?(output, "\"#{pid}\"")
    else
      {_, status} = System.cmd("kill", ["-0", pid], stderr_to_stdout: true)
      status == 0
    end
  end

  # Locate one argv value without interpreting shell syntax or escaping.
  defp argument(args, flag), do: args |> Enum.drop_while(&(&1 != flag)) |> Enum.at(1)
  # Minimal bounded transport fixture, independent of curriculum correctness.
  defp payload,
    do: %{
      messages: [%{role: "user", content: "learner & $() text"}],
      response_format: %{json_schema: %{schema: %{type: "object"}}}
    }

  # Server-owned configuration supplies an explicit deterministic process seam.
  defp config(runner),
    do: [
      allow_codex: true,
      codex_executable: "synthetic-codex",
      codex_timeout_ms: 123,
      codex_runner: runner
    ]
end
