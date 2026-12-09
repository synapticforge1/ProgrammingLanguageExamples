# Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Ranking functions corrected during the conversion (user-approved).
from collections import defaultdict
from itertools import islice

class RankingMethodsPython:

    class IntRanker:
        def rank(self, iterable, start):
            raise NotImplementedError

    class DoubleRanker:
        def rank(self, iterable, start):
            raise NotImplementedError

    @staticmethod
    def mcRank(iterable, start):
        n = 0

        while n < len(iterable):
            end = n
            while end + 1 < len(iterable) and iterable[end + 1][0] == iterable[n][0]:
                end += 1
            for k in range(n, end + 1):
                yield (end + start, iterable[k])
            n = end + 1

    @staticmethod
    def scRank(iterable, start):
        last_result = None
        rank = start
        n = 0

        while n < len(iterable):
            item = iterable[n]
            if item[0] != last_result:
                rank = n + start
            last_result = item[0]
            n += 1
            yield (rank, item)

    @staticmethod
    def dRank(iterable, start):
        last_result = None
        last_rank = start - 1
        n = 0

        while n < len(iterable):
            item = iterable[n]
            if item[0] != last_result:
                last_result = item[0]
                last_rank += 1
            n += 1
            yield (last_rank, item)

    @staticmethod
    def oRank(iterable, start):
        for i in range(len(iterable)):
            yield (i + start, iterable[i])

    @staticmethod
    def fRank(iterable, start):
        n = 0

        while n < len(iterable):
            end = n
            while end + 1 < len(iterable) and iterable[end + 1][0] == iterable[n][0]:
                end += 1
            mean = (n + end) / 2 + start
            for k in range(n, end + 1):
                yield (mean, iterable[k])
            n = end + 1

    @staticmethod
    def main():
        scores = [
            (44, "Solomon"),
            (42, "Jason"),
            (42, "Errol"),
            (41, "Garry"),
            (41, "Bernard"),
            (41, "Barry"),
            (39, "Stephen")
        ]

        print("\nScores to be ranked (best first):")
        for entry in scores:
            print(f"        {entry[0]} {entry[1]}")

        rankers = [
            RankingMethodsPython.IntRanker(),
            RankingMethodsPython.IntRanker(),
            RankingMethodsPython.IntRanker(),
            RankingMethodsPython.IntRanker(),
            RankingMethodsPython.DoubleRanker()
        ]

        rankers[0].rank = RankingMethodsPython.scRank
        rankers[1].rank = RankingMethodsPython.mcRank
        rankers[2].rank = RankingMethodsPython.dRank
        rankers[3].rank = RankingMethodsPython.oRank
        rankers[4].rank = RankingMethodsPython.fRank

        ranker_names = ["scRank", "mcRank", "dRank", "oRank", "fRank"]

        for i, ranker in enumerate(rankers):
            print(f"\n{ranker_names[i]}:")
            if isinstance(ranker, RankingMethodsPython.DoubleRanker):
                for entry in ranker.rank(scores, 1):
                    print(f"  {entry[0]:3.1f}, [{entry[1][0]}, '{entry[1][1]}']")
            else:
                for entry in ranker.rank(scores, 1):
                    print(f"  {entry[0]:3d}, [{entry[1][0]}, '{entry[1][1]}']")

if __name__ == "__main__":
    RankingMethodsPython.main()

