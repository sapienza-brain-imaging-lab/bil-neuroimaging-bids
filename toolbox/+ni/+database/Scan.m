classdef (HandleCompatible) Scan < ni.database.internal.DatabaseItem
	properties (Access = protected, Constant)
		defaultProps			= ["id", "subject", "session", "sessionId"]
	end

	methods (Access = ?ni.database.internal.DatabaseItem)
		function this = Scan
		end
	end

	methods (Access = public, Sealed)
		function m = metadata (this)
			arguments
				this(1,:)		ni.database.Scan
			end

			if isempty(this)
				m = struct([]);
			else
				m = getMetadata([this.database], this);
				if isscalar(this)
					m = m{1};
				end
			end
		end

		function p = protocol (this)
			arguments
				this(1,:)		ni.database.Scan
			end

			if isempty(this)
				p = ni.glm.fmri.Protocol.empty;
			else
				p = getProtocol([this.database], this);
			end
		end

		function f = fileName (this, arg)
			arguments
				this(1,:)		ni.database.Scan
			end

			arguments (Repeating)
				arg
			end

			if isempty(this)
				f = string.empty;
			else
				f = getFileName([this.database], this, arg{:});
			end
		end

		function R = reference (this)
			arguments
				this(1,:)		ni.database.Scan
			end

			if isempty(this)
				R = ni.reference.dataset.Map.empty;
			else
				R = getReference([this.database], this);
			end
		end

		function R = surface (this)
			arguments
				this(1,:)		ni.database.Scan
			end

			if isempty(this)
				R = ni.reference.surface.Surface.empty;
			else
				R = getSurface([this.database], this);
			end
		end

		function R = anatomy (this)
			arguments
				this(1,:)		ni.database.Scan
			end

			if isempty(this)
				R = ni.reference.dataset.Map.empty;
			else
				R = getAnatomy([this.database], this);
			end
		end
	end
end
