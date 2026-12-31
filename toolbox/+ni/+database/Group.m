classdef (HandleCompatible) Group < ni.database.internal.DatabaseItem
	properties (Access = protected, Constant)
		defaultProps			= ["id"]
	end
	
	methods (Access = ?ni.database.internal.DatabaseItem)
		function this = Group
		end
	end
end
