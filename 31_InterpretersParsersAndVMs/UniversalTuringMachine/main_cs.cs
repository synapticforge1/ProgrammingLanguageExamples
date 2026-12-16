// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The five-state timing run and the async methods are left out; the tape is printed in the shared format.
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

public class TuringMachine
{
    public static void Main() {
        Console.WriteLine("incr machine\n");
        var incrementer = new TuringMachine("q0", 'B', "qf").WithTransitions(
            ("q0", '1', '1', Right, "q0"),
            ("q0", 'B', '1', Stay,  "qf")
        )
        .WithInput("111");
        foreach (var _ in incrementer.Run()) PrintLine(incrementer);

        Console.WriteLine("\nbusy beaver\n");
        var threeStateBusyBeaver = new TuringMachine("a", '0', "halt").WithTransitions(
            ("a", '0', '1', Right, "b"),
            ("a", '1', '1', Left,  "c"),
            ("b", '0', '1', Left,  "a"),
            ("b", '1', '1', Right, "b"),
            ("c", '0', '1', Left,  "b"),
            ("c", '1', '1', Stay,  "halt")
        );
        foreach (var _ in threeStateBusyBeaver.Run()) PrintLine(threeStateBusyBeaver);

        Console.WriteLine("\nsorting test\n");
        var sorter = new TuringMachine("A", '0', "STOP").WithTransitions(
            ("A", '1', '1', Right, "A"),
            ("A", '2', '3', Right, "B"),
            ("A", '0', '0', Left,  "E"),
            ("B", '1', '1', Right, "B"),
            ("B", '2', '2', Right, "B"),
            ("B", '0', '0', Left,  "C"),
            ("C", '1', '2', Left,  "D"),
            ("C", '2', '2', Left,  "C"),
            ("C", '3', '2', Left,  "E"),
            ("D", '1', '1', Left,  "D"),
            ("D", '2', '2', Left,  "D"),
            ("D", '3', '1', Right, "A"),
            ("E", '1', '1', Left,  "E"),
            ("E", '0', '0', Right, "STOP")
        )
        .WithInput("22212212121212");
        foreach (var _ in sorter.Run()) PrintLine(sorter);

        void PrintLine(TuringMachine tm) => Console.WriteLine(tm.State + " \t " + tm.TapeString);
    }

    public const int Left = -1, Stay = 0, Right = 1;

    private readonly Tape tape;
    private readonly string initialState;
    private readonly HashSet<string> terminatingStates;
    private Dictionary<(string state, char read), (char write, int move, string toState)> transitions;

    public TuringMachine(string initialState, char blankSymbol, params string[] terminatingStates) {
        State = this.initialState = initialState;
        tape = new Tape(blankSymbol);
        this.terminatingStates = terminatingStates.ToHashSet();
    }

    public TuringMachine WithTransitions(
        params (string state, char read, char write, int move, string toState)[] transitions)
    {
        this.transitions = transitions.ToDictionary(k => (k.state, k.read), k => (k.write, k.move, k.toState));
        return this;
    }

    public TuringMachine Reset() {
        State = initialState;
        Steps = 0;
        tape.Reset();
        return this;
    }

    public TuringMachine WithInput(string input) {
        tape.Input(input);
        return this;
    }

    public int Steps { get; private set; }
    public string State { get; private set; }
    public bool Success => terminatingStates.Contains(State);
    public int TapeLength => tape.Length;
    public string TapeString => tape.ToString();

    public IEnumerable<string> Run() {
        yield return State;
        while (Step()) yield return State;
    }

    private bool Step() {
        if (!transitions.TryGetValue((State, tape.Current), out var action)) return false;
        tape.Current = action.write;
        tape.Move(action.move);
        State = action.toState;
        Steps++;
        return true;
    }

    private class Tape
    {
        private List<char> forwardTape = new List<char>(), backwardTape = new List<char>();
        private int head = 0;
        private char blank;

        public Tape(char blankSymbol) => forwardTape.Add(blank = blankSymbol);

        public void Reset() {
            backwardTape.Clear();
            forwardTape.Clear();
            head = 0;
            forwardTape.Add(blank);
        }

        public void Input(string input) {
            Reset();
            forwardTape.Clear();
            forwardTape.AddRange(input);
        }

        public void Move(int direction) {
            head += direction;
            if (head >= 0 && forwardTape.Count <= head) forwardTape.Add(blank);
            if (head < 0 && backwardTape.Count <= ~head) backwardTape.Add(blank);
        }

        public char Current {
            get => head < 0 ? backwardTape[~head] : forwardTape[head];
            set {
                if (head < 0) backwardTape[~head] = value;
                else forwardTape[head] = value;
            }
        }

        public int Length => backwardTape.Count + forwardTape.Count;

        public override string ToString() {
            int h = backwardTape.Count + head;
            var builder = new StringBuilder();
            int k = 0;
            foreach (var c in backwardTape.AsEnumerable().Reverse().Concat(forwardTape)) {
                builder.Append(k == h ? "[" + c + "] " : c + " ");
                k++;
            }
            return builder.ToString();
        }
    }
}
