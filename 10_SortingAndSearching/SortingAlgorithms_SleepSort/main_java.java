// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (class renamed Main, threads joined, 50 ms per unit). See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CountDownLatch;

public class Main {
	public static void sleepSortAndPrint(int[] nums) throws InterruptedException {
		final CountDownLatch doneSignal = new CountDownLatch(nums.length);
		List<Thread> threads = new ArrayList<>();
		for (final int num : nums) {
			Thread t = new Thread(new Runnable() {
				public void run() {
					doneSignal.countDown();
					try {
						doneSignal.await();

						Thread.sleep(num * 50);
						System.out.print(num + " ");
					} catch (InterruptedException e) {
						e.printStackTrace();
					}
				}
			});
			threads.add(t);
			t.start();
		}
		for (Thread t : threads) t.join();
		System.out.println();
	}
	public static void main(String[] args) throws InterruptedException {
		int[] nums = {3, 1, 4, 1, 5, 9, 2, 6};
		StringBuilder sb = new StringBuilder();
		for (int i = 0; i < nums.length; i++) sb.append(i > 0 ? " " : "").append(nums[i]);
		System.out.println(sb);
		sleepSortAndPrint(nums);
	}
}
