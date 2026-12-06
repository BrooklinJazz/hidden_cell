defmodule HiddenCellTest do
  use ExUnit.Case, async: true

  import Kino.Test

  setup :configure_livebook_bridge

  test "registers HiddenCell as a smart cell" do
    definitions = Kino.SmartCell.definitions()

    assert Enum.any?(definitions, fn def ->
             def.module == HiddenCell and def.name == "Hidden Cell"
           end)
  end

  test "initializes with default attrs" do
    {kino, source} = start_smart_cell!(HiddenCell, %{})

    assert source == ""
    assert connect(kino) == %{source: "", title: "Hidden Cell"}
  end

  test "restores state from persisted attrs" do
    attrs = %{"source" => "Enum.to_list(1..15)", "title" => "My Hidden Code"}
    {kino, source} = start_smart_cell!(HiddenCell, attrs)

    assert source == "Enum.to_list(1..15)"
    assert connect(kino) == %{source: "Enum.to_list(1..15)", title: "My Hidden Code"}
  end

  test "updates source on update_source event" do
    {kino, _source} = start_smart_cell!(HiddenCell, %{})

    push_event(kino, "update_source", %{"source" => "1 + 1"})

    assert_broadcast_event(kino, "update_source", %{"source" => "1 + 1"})

    assert_smart_cell_update(
      kino,
      %{"source" => "1 + 1", "title" => "Hidden Cell"},
      "1 + 1"
    )
  end

  test "updates title on update_title event" do
    {kino, _source} = start_smart_cell!(HiddenCell, %{"source" => "IO.puts(:hi)"})

    push_event(kino, "update_title", %{"title" => "Custom Title"})

    assert_broadcast_event(kino, "update_title", %{"title" => "Custom Title"})

    assert_smart_cell_update(
      kino,
      %{"source" => "IO.puts(:hi)", "title" => "Custom Title"},
      "IO.puts(:hi)"
    )
  end
end
