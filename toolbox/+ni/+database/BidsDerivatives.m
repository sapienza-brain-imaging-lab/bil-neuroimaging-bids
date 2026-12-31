classdef BidsDerivatives < ni.database.internal.BidsDataset
	properties (GetAccess = public, SetAccess = immutable)
		tag(1,1)			string
		rawDataset(1,:)		ni.database.BidsDataset
	end
	
	methods (Access = public)
		function this = BidsDerivatives (rawDataset, folder, arg)
			arguments
				rawDataset(1,1)		ni.database.BidsDataset
				folder(1,1)			string {mustBeFolder}
			end
			
			arguments
				arg.Create(1,1)		logical = false
			end
			
			this = this@ni.database.internal.BidsDataset(folder, 'Create', arg.Create);
			[~, this.tag] = fileparts(folder);
			this.rawDataset = rawDataset;
			this.isDerivative = true;
		end
		
		function [scan, ex] = original (this, scan)
			arguments
				this(1,1)	ni.database.BidsDerivatives
				scan(1,:)	ni.database.Scan
			end
			
			assert(all([scan.database] == this));
			scan = findScans(this, string([scan.id]));
			id = getOriginal(this, scan, true);
			ex = scansExist(this.rawDataset, id);
			scan = ni.database.internal.DatabaseItem.create(this.rawDataset, "scan", id(ex));
		end
	end
	
	methods (Access = protected)
		function f = getScanFileName (this, id, type)
			if nargin < 3
				type = "image";
			end
			if any(type == ["events","regressors","rawmetadata"])
				scan = findScans(this, id);
				f = getScanFileName(this.rawDataset, getOriginal(this, scan, true), type);
			else
				f = getScanFileName@ni.database.internal.BidsDataset(this, id, type);
			end
		end

		function T = retrieveSubjectMetadata (this, subjectIds)
			T = retrieveSubjectMetadata(this.rawDataset, subjectIds);
		end
	end
end