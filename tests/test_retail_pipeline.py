import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / "scripts"))
import run_full_pipeline as pipeline


class TestRetailDemandPipeline(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.fdir = pipeline.REPO_ROOT / "data" / "test_fixture_ONLY"
        pipeline.create_test_fixture(cls.fdir)
        cls.res = pipeline.run_analysis(cls.fdir, is_test_fixture=True)

    def test_holiday_dedup_prevents_fanout(self):
        self.assertGreater(self.res["naive_join_rows"], self.res["base_rows"])
        self.assertEqual(self.res["safe_join_rows"], self.res["base_rows"])

    def test_oil_prices_filled_cleanly(self):
        self.assertEqual(self.res["null_oil_after_fill"], 0)

    def test_baseline_rmsle_computes_cleanly(self):
        self.assertGreaterEqual(self.res["baseline_rmsle_7d_naive"], 0.0)
        self.assertLess(self.res["baseline_rmsle_7d_naive"], 2.0)


if __name__ == "__main__":
    unittest.main()
