package noteking

import "testing"

func TestFormatProjects(t *testing.T) {
	stats := &Stats{StandaloneNotes: 0}
	projects := []Project{
		{ID: 3, Name: "Research", NotesCount: 5},
		{ID: 1, Name: "AI", NotesCount: 1},
		{ID: 2, Name: "Notes", NotesCount: 1},
	}

	got := FormatProjects(stats, projects)
	want := "Standalone  ([gray]0[white])\nAI          ([green]1[white])\nNotes       ([green]1[white])\nResearch    ([green]5[white])"
	if got != want {
		t.Fatalf("FormatProjects() mismatch:\ngot:\n%s\nwant:\n%s", got, want)
	}
}

func TestFormatProjectsEmptyAndNilStats(t *testing.T) {
	got := FormatProjects(nil, nil)
	want := "Standalone  ([gray]0[white])"
	if got != want {
		t.Fatalf("FormatProjects(nil, nil) = %q, want %q", got, want)
	}
}

func TestFormatProjectsEscapesBrackets(t *testing.T) {
	stats := &Stats{StandaloneNotes: 2}
	projects := []Project{
		{ID: 1, Name: "[Work]", NotesCount: 4},
	}

	got := FormatProjects(stats, projects)
	want := "Standalone  ([green]2[white])\n[[]Work]      ([green]4[white])"
	if got != want {
		t.Fatalf("FormatProjects() mismatch:\ngot:\n%s\nwant:\n%s", got, want)
	}
}
