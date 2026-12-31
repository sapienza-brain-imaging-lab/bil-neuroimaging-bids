classdef QueryTest < matlab.unittest.TestCase
	%QUERYTEST Test the conditions used to search in a dataset

	methods (Test)
		function missingNumbers (this)
			% NaN is used for the entities that are not in the name of a file
			value = [1; 2; NaN];
			this.verifyEqual(run(query.in([2, NaN]), value), [2; NaN]);
			this.verifyEqual(run(query.in([1, 2]), value), [1; 2]);
			this.verifyEqual(run(query.nin([2, NaN]), value), 1);
		end
	end
end
