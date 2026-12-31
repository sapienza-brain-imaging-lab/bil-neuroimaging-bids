function mustBeBidsLabel (str)
	%NI.DATABASE.MUSTBEBIDSLABEL    Validate a label of a BIDS file name

	arguments
		str(1,1)	string
	end

	assert(matches(str, regexpPattern("^[A-Za-z0-9]+$")), "Invalid BIDS label: '%s'.", str);
end
