classdef (HandleCompatible) Subject < ni.database.internal.DatabaseItem
	properties (Access = protected, Constant)
		defaultProps			= ["id", "group"]
	end
	
	methods (Access = ?ni.database.internal.DatabaseItem)
		function this = Subject
		end
	end
end
