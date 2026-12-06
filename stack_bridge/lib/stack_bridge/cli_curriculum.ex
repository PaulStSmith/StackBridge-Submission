defmodule StackBridge.CliCurriculum do
  @moduledoc "CLI-only curriculum stages for the learner-requested onboarding journey."

  @doc "Proposes an outline using the signed-in CLI and existing validation."
  def outline(profile, draft),
    do: StackBridge.CurriculumGenerator.outline(profile, draft, backend: :codex)

  @doc "Develops one milestone using CLI without changing the accepted plan."
  def expand(profile, draft, id),
    do: StackBridge.CurriculumGenerator.expand(profile, draft, id, backend: :codex)
end
