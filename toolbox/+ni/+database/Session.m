classdef (HandleCompatible) Session < ni.database.internal.DatabaseItem
	properties (Access = protected, Constant)
		defaultProps			= ["id", "subject", "session"]
	end
	
	methods (Access = ?ni.database.internal.DatabaseItem)
		function this = Session
		end
	end
end	
