from pathlib import Path
import sys

repo_root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(repo_root))
sys.path.insert(0, str(repo_root / "aipython"))

from aipython.searchProblem import Arc, Path as SearchPath, Search_problem_from_explicit_graph

from aipython.searchGeneric import AStarSearcher


class TracingAStarSearcher(AStarSearcher):
    def describe(self, path):
        g = path.cost
        h = self.problem.heuristic(path.end())
        return f"{path} (g={g}, h={h}, f={g + h})"

    def search(self):
        while not self.empty_frontier():
            paths = sorted(
                self.frontier,
                key=lambda path: path.cost + self.problem.heuristic(path.end()),
            )
            print("Frontier:", [self.describe(path) for path in paths])

            self.path = self.frontier.pop()
            self.num_expanded += 1
            print("Selected:", self.describe(self.path))

            if self.problem.is_goal(self.path.end()):
                self.solution = self.path
                print(f"Solution: {self.path} (cost: {self.path.cost})")
                print(
                    f"{self.num_expanded - 1} paths expanded; "
                    f"{len(self.frontier)} remain in the frontier"
                )
                return self.path

            for arc in reversed(list(self.problem.neighbors(self.path.end()))):
                self.add_to_frontier(SearchPath(self.path, arc))

        print(f"No solution. {self.num_expanded} paths were selected.")


problem1 = Search_problem_from_explicit_graph(
    "Problem1",
    nodes={"a", "b", "c", "d", "e", "f", "g"},
    arcs=[
        Arc("a", "b", 5),
        Arc("a", "c", 5),
        Arc("b", "d", 5),
        Arc("b", "e", 2),
        Arc("e", "c", 2),
        Arc("e", "g", 3),
        Arc("c", "f", 2),
        Arc("c", "g", 5),
        Arc("f", "g", 1),
    ],
    start="a",
    goals={"g"},
    hmap={"a": 7, "b": 3, "c": 4, "d": 2, "e": 3, "f": 2, "g": 0},
)


astar_searcher = TracingAStarSearcher(problem1)
astar_searcher.search()