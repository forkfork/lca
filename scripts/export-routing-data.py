#!/usr/bin/env python3
"""Export local LCA traces without running a model or changing agent behavior."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'evals'))
from trace_dataset import main
if __name__=='__main__':main()
