function l2_plotWeights(names,W,labels,caption)
    %L2_PLOTWEIGHTS Context already provided in Student files.
    figure('Name',caption);
    bar(100*W,'grouped');
    ylabel('Portfolio weight (%)'); xlabel('Asset');
    set(gca,'XTick',1:numel(names),'XTickLabel',names);
    xtickangle(25);
    legend(labels,'Interpreter','none','Location','northoutside','Orientation','horizontal');
    title(caption,'Interpreter','none'); grid on;
end
